#ifndef BATCH_SHIM_H
#define BATCH_SHIM_H

#include "llama.h"
#include <stdint.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * Safe batch add function
 * 
 * Adds a token to the batch at the specified index with proper
 * handling of the nested pointer structures.
 * 
 * @param batch       The llama_batch struct (passed by pointer)
 * @param idx         Index in the batch to add the token
 * @param token       The token ID to add
 * @param pos         The position of the token
 * @param seq_ids     Array of sequence IDs for this token
 * @param n_seq_ids   Number of sequence IDs
 * @param logits      1 if logits should be computed for this token, 0 otherwise
 */
void shim_batch_add(
    struct llama_batch* batch,
    int32_t idx,
    llama_token token,
    llama_pos pos,
    const llama_seq_id* seq_ids,
    int32_t n_seq_ids,
    int8_t logits
);

/**
 * Clear the batch
 * 
 * Resets the n_tokens counter to 0.
 * 
 * @param batch  The llama_batch struct to clear
 */
void shim_batch_clear(struct llama_batch* batch);

/**
 * Create a single-token batch view
 * 
 * Wrapper around llama_batch_get_one that handles the C struct properly.
 * 
 * @param tokens    Array of tokens
 * @param n_tokens  Number of tokens
 * @param pos_0     Starting position
 * @param seq_id    Sequence ID
 * @return          A llama_batch configured for these tokens
 */
struct llama_batch shim_batch_get_one(
    llama_token* tokens,
    int32_t n_tokens,
    llama_pos pos_0,
    llama_seq_id seq_id
);

/**
 * Safe access to sequence ID pointer
 * 
 * Returns a pointer to the seq_id array for a given batch index.
 * This allows Julia to write sequence IDs safely.
 * 
 * @param batch  The llama_batch struct
 * @param idx    Index in the batch
 * @return       Pointer to the seq_id array for this index
 */
llama_seq_id* shim_batch_get_seq_id_ptr(struct llama_batch* batch, int32_t idx);

/**
 * Get the n_tokens field
 * 
 * @param batch  The llama_batch struct
 * @return       Current number of tokens in the batch
 */
int32_t shim_batch_get_n_tokens(const struct llama_batch* batch);

/**
 * Set the n_tokens field
 * 
 * @param batch     The llama_batch struct
 * @param n_tokens  New token count
 */
void shim_batch_set_n_tokens(struct llama_batch* batch, int32_t n_tokens);

#ifdef __cplusplus
}
#endif

#endif /* BATCH_SHIM_H */