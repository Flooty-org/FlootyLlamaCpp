// flooty_chat.cpp — C ABI shim: FlootyLlamaCpp delegates prompt rendering +
// output parsing to llama.cpp's template engine. Exception-safe at the ABI.
// parse_all tokenizes the full generated text (common_chat_input_tokenize) so
// the autoparser gets a token stream — matching llama-server — then finish()es.
#include "chat.h"
#include "llama.h"
#include <string>
#include <memory>
#include <vector>
#include <cstdlib>
#include <cstring>
#include <cstdio>
#include <exception>
#include <map>
#include <mutex>

extern "C" {

struct flooty_chat_ctx {
    common_chat_templates_ptr    tmpls;
    common_chat_templates_inputs inputs;
    const llama_vocab *          vocab = nullptr;
    std::unique_ptr<common_chat_session> sess;
    std::string prev_content, prev_reason;
    size_t      prev_tools = 0;
};

static char * dup_cstr(const std::string & s) {
    char * r = (char *) std::malloc(s.size() + 1);
    if (!r) return nullptr;
    std::memcpy(r, s.c_str(), s.size() + 1);
    return r;
}
static void parse_records(const char * msgs, common_chat_templates_inputs & in) {
    std::string s = msgs ? msgs : "";
    size_t i = 0;
    auto split_keep = [](const std::string & str, char delim) {
        std::vector<std::string> parts;
        size_t b = 0;
        while (true) {
            size_t f = str.find(delim, b);
            if (f == std::string::npos) { parts.push_back(str.substr(b)); break; }
            parts.push_back(str.substr(b, f - b));
            b = f + 1;
        }
        return parts;
    };
    while (i < s.size()) {
        size_t e = s.find('\x1e', i); if (e == std::string::npos) e = s.size();
        std::string rec = s.substr(i, e - i);
        if (!rec.empty()) {
            auto parts = split_keep(rec, '\x1f');
            common_chat_msg m;
            m.role = parts.size() > 0 ? parts[0] : "user";
            m.content = parts.size() > 1 ? parts[1] : "";
            if (parts.size() > 2) m.reasoning_content = parts[2];
            if (parts.size() > 3 && !parts[3].empty()) {
                for (auto & call : split_keep(parts[3], '\x1c')) {
                    auto f = split_keep(call, '\x1d');
                    common_chat_tool_call tc;
                    tc.name = f.size() > 0 ? f[0] : "";
                    tc.arguments = f.size() > 1 ? f[1] : "";
                    tc.id = f.size() > 2 ? f[2] : "";
                    m.tool_calls.push_back(tc);
                }
            }
            if (parts.size() > 4) m.tool_call_id = parts[4];
            in.messages.push_back(m);
        }
        i = e + 1;
    }
}

// Cache parsed templates per model (raw pointer; owned by the cache for the
// process lifetime): re-initializing on every render is allocation-heavy
// and was observed to bad_alloc under memory pressure.
static std::map<const void *, common_chat_templates_ptr> g_tmpl_cache;
static std::mutex g_tmpl_cache_mu;
static common_chat_templates * cached_templates_raw(const llama_model * m) {
    const void * key = (const void *) m;
    std::lock_guard<std::mutex> lk(g_tmpl_cache_mu);
    auto it = g_tmpl_cache.find(key);
    if (it != g_tmpl_cache.end()) return it->second.get();
    auto tmpls = common_chat_templates_init(m, "", "", "");
    common_chat_templates * raw = tmpls.get();
    g_tmpl_cache[key] = std::move(tmpls);
    return raw;
}

char * flooty_chat_render2(const void * model, const char * msgs, int add_generation_prompt, int enable_thinking) {
    try {
        common_chat_templates * tmpls = cached_templates_raw((const llama_model *) model);
        common_chat_templates_inputs in;
        in.use_jinja = true; in.add_generation_prompt = add_generation_prompt != 0;
        in.enable_thinking = enable_thinking != 0; in.reasoning_format = COMMON_REASONING_FORMAT_AUTO;
        parse_records(msgs, in);
        auto params = common_chat_templates_apply(tmpls, in);
        return dup_cstr(params.prompt.str());
    } catch (const std::exception & e) { std::fprintf(stderr, "[flooty_chat] render: %s\n", e.what()); return nullptr; }
    catch (...) { return nullptr; }
}

extern "C" char * flooty_chat_render(const void * model, const char * msgs, int add_generation_prompt) {
    return flooty_chat_render2(model, msgs, add_generation_prompt, 1);
}

void * flooty_chat_open(const void * model, int reasoning_format, int use_jinja, const char * msgs) {
    try {
        auto * c = new flooty_chat_ctx();
        auto * m = (const llama_model *) model;
        c->tmpls = common_chat_templates_init(m, "", "", "");
        c->vocab = llama_model_get_vocab(m);
        c->inputs.use_jinja = use_jinja != 0;
        c->inputs.reasoning_format = (common_reasoning_format) reasoning_format;
        c->inputs.enable_thinking = true;
        parse_records(msgs, c->inputs);
        return c;
    } catch (const std::exception & e) { std::fprintf(stderr, "[flooty_chat] open: %s\n", e.what()); return nullptr; }
    catch (...) { return nullptr; }
}

// Incremental parse of the REAL token stream (like llama-server): feed one
// sampled token at a time as common_chat_input(piece, token_id). This is what
// lets llama.cpp's parser strip control tokens (<|im_end|>, channel markers)
// correctly — re-tokenizing concatenated text (parse_all) does not.
//   token >= 0 : feed (partial).  token < 0 : finish.
void flooty_chat_step(void * h, int token, int is_partial,
                      const char ** out_reason, const char ** out_content,
                      const char ** out_tools) {
    *out_reason = *out_content = *out_tools = nullptr;
    try {
        auto * c = (flooty_chat_ctx *) h;
        if (!c) return;
        if (!c->sess) c->sess.reset(new common_chat_session(c->tmpls.get(), c->vocab, c->inputs));
        common_chat_input in;
        if (token >= 0) {
            char buf[512];
            int n = llama_token_to_piece(c->vocab, (llama_token) token, buf, (int) sizeof(buf), 0, true);
            if (n < 0) {
                std::vector<char> big((size_t)(-n) + 1);
                n = llama_token_to_piece(c->vocab, (llama_token) token, big.data(), (int) big.size(), 0, true);
                if (n > 0) in.append(std::string(big.data(), (size_t) n), (llama_token) token);
            } else if (n > 0) {
                in.append(std::string(buf, (size_t) n), (llama_token) token);
            }
        }
        const common_chat_msg & m = is_partial ? c->sess->feed(in) : c->sess->finish(in);

        std::string dc, dr;
        if (m.content.size() >= c->prev_content.size() &&
            m.content.compare(0, c->prev_content.size(), c->prev_content) == 0)
            dc = m.content.substr(c->prev_content.size());
        else if (m.content != c->prev_content) dc = m.content;
        if (m.reasoning_content.size() >= c->prev_reason.size() &&
            m.reasoning_content.compare(0, c->prev_reason.size(), c->prev_reason) == 0)
            dr = m.reasoning_content.substr(c->prev_reason.size());
        else if (m.reasoning_content != c->prev_reason) dr = m.reasoning_content;

        std::string tools;
        for (size_t i = c->prev_tools; i < m.tool_calls.size(); ++i) {
            if (!tools.empty()) tools += "\n";
            tools += m.tool_calls[i].arguments;
        }
        c->prev_content = m.content;
        c->prev_reason  = m.reasoning_content;
        c->prev_tools   = m.tool_calls.size();

        *out_reason  = dr.empty() ? nullptr : dup_cstr(dr);
        *out_content = dc.empty() ? nullptr : dup_cstr(dc);
        *out_tools   = tools.empty() ? nullptr : dup_cstr(tools);
    } catch (const std::exception & e) {
        std::fprintf(stderr, "[flooty_chat] step: %s\n", e.what());
        *out_reason = *out_content = *out_tools = nullptr;
    } catch (...) { *out_reason = *out_content = *out_tools = nullptr; }
}

// Parse a COMPLETE reply: tokenize the text, finish() the session, emit
// content / reasoning / tool-call arguments (full, not deltas).
void flooty_chat_parse_all(void * h, const char * text,
                           const char ** out_reason, const char ** out_content,
                           const char ** out_tools) {
    *out_reason = *out_content = *out_tools = nullptr;
    try {
        auto * c = (flooty_chat_ctx *) h;
        if (!c) return;
        common_chat_input in = common_chat_input_tokenize(c->vocab, std::string(text ? text : ""));
        common_chat_session sess(c->tmpls.get(), c->vocab, c->inputs);
        const common_chat_msg & m = sess.finish(in);
        *out_reason  = m.reasoning_content.empty() ? nullptr : dup_cstr(m.reasoning_content);
        *out_content = m.content.empty() ? nullptr : dup_cstr(m.content);
        std::string tools;
        for (auto & tc : m.tool_calls) { if (!tools.empty()) tools += "\n"; tools += tc.arguments; }
        *out_tools = tools.empty() ? nullptr : dup_cstr(tools);
    } catch (const std::exception & e) {
        std::fprintf(stderr, "[flooty_chat] parse_all: %s\n", e.what());
        *out_reason = *out_content = *out_tools = nullptr;
    } catch (...) { *out_reason = *out_content = *out_tools = nullptr; }
}

void flooty_chat_free(char * s) { std::free(s); }
void flooty_chat_close(void * h) { delete (flooty_chat_ctx *) h; }

} // extern "C"
