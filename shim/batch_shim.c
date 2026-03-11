#include "batch_shim.h"
#include <string.h>

void shim_batch_add(
    struct llama_batch* batch,
    int32_t idx,
    llama_token token,
    llama_pos pos,
    const llama_seq_id* seq_ids,
    int32_t n_seq_ids,
    int8_t logits
) {
    if (batch == NULL || idx < 0 || idx >= batch->n_tokens) {
        return;
    }
    
    // Set token
    batch->token[idx] = token;
    
    // Set position
    batch->pos[idx] = pos;
    
    // Set number of sequence IDs
    batch->n_seq_id[idx] = n_seq_ids;
    
    // Copy sequence IDs
    if (seq_ids != NULL && n_seq_ids > 0 && batch->seq_id[idx] != NULL) {
        memcpy(batch->seq_id[idx], seq_ids, n_seq_ids * sizeof(llama_seq_id));
    }
    
    // Set logits flag
    batch->logits[idx] = logits;
}

void shim_batch_clear(struct llama_batch* batch) {
    if (batch != NULL) {
        batch->n_tokens = 0;
    }
}

struct llama_batch shim_batch_get_one(
    llama_token* tokens,
    int32_t n_tokens,
    llama_pos pos_0,
    llama_seq_id seq_id
) {
    return llama_batch_get_one(tokens, n_tokens, pos_0, seq_id);
}

llama_seq_id* shim_batch_get_seq_id_ptr(struct llama_batch* batch, int32_t idx) {
    if (batch == NULL || idx < 0 || batch->seq_id == NULL) {
        return NULL;
    }
    return batch->seq_id[idx];
}

int32_t shim_batch_get_n_tokens(const struct llama_batch* batch) {
    if (batch == NULL) {
        return 0;
    }
    return batch->n_tokens;
}

void shim_batch_set_n_tokens(struct llama_batch* batch, int32_t n_tokens) {
    if (batch != NULL) {
        batch->n_tokens = n_tokens;
    }
}