// flooty_chat.cpp — C ABI shim: FlootyLlamaCpp delegates prompt rendering +
// output parsing to llama.cpp's template engine. Exception-safe at the ABI.
// parse_all tokenizes the full generated text (common_chat_input_tokenize) so
// the autoparser gets a token stream — matching llama-server — then finish()es.
#include "chat.h"
#include "llama.h"
#include <string>
#include <memory>
#include <cstdlib>
#include <cstring>
#include <cstdio>
#include <exception>

extern "C" {

struct flooty_chat_ctx {
    common_chat_templates_ptr    tmpls;
    common_chat_templates_inputs inputs;
    const llama_vocab *          vocab = nullptr;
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
    while (i < s.size()) {
        size_t e = s.find('\x1e', i); if (e == std::string::npos) e = s.size();
        std::string rec = s.substr(i, e - i);
        if (!rec.empty()) {
            size_t f = rec.find('\x1f');
            common_chat_msg m;
            if (f == std::string::npos) { m.role = "user"; m.content = rec; }
            else { m.role = rec.substr(0, f); m.content = rec.substr(f + 1); }
            in.messages.push_back(m);
        }
        i = e + 1;
    }
}

char * flooty_chat_render(const void * model, const char * msgs, int add_generation_prompt) {
    try {
        auto tmpls = common_chat_templates_init((const llama_model *) model, "", "", "");
        common_chat_templates_inputs in;
        in.use_jinja = true; in.add_generation_prompt = add_generation_prompt != 0;
        in.enable_thinking = true; in.reasoning_format = COMMON_REASONING_FORMAT_AUTO;
        parse_records(msgs, in);
        auto params = common_chat_templates_apply(tmpls.get(), in);
        return dup_cstr(params.prompt.str());
    } catch (const std::exception & e) { std::fprintf(stderr, "[flooty_chat] render: %s\n", e.what()); return nullptr; }
    catch (...) { return nullptr; }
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
