#ifndef ASM_VECTOR_H
#define ASM_VECTOR_H

#include <stddef.h>

typedef struct{
    void *array;
    size_t size;
    size_t capacity;
    size_t elem_size;
} Vector;

Vector *create_vector(size_t type_size);
int destroy_vector(Vector* v);
int vector_push(Vector* v, const void *elem);
int vector_pop(Vector* v, void* out);
size_t vector_get_size(Vector* v);
size_t vector_get_capacity(Vector* v);

#endif
