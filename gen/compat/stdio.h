/* Minimal stdio.h shim for Clang.jl header parsing only.
 * llama.h / ggml.h need FILE for a few file-pointer APIs; we never emit
 * real libc bindings from this header (see generator.toml ignore list).
 */
#ifndef FLOOTY_STDIO_H
#define FLOOTY_STDIO_H

typedef struct _IO_FILE FILE;

#define EOF (-1)

#endif /* FLOOTY_STDIO_H */
