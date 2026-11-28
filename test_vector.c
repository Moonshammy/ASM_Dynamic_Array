// test_vector.c
#include <stdio.h>
#include <windows.h>
#include "vector.h"

static int failures = 0;

#define CHECK(cond) do { \
    if (cond) printf("PASS: %s\n", #cond); \
    else    { printf("FAIL: %s (line %d)\n", #cond, __LINE__); failures++; } \
} while (0)

// The C layout must match the assembly layout, or every field read is wrong.
_Static_assert(sizeof(Vector) == 32, "Vector must be 32 bytes");
_Static_assert(offsetof(Vector, elem_size) == 24, "elem_size offset mismatch");

int main(void) {
    // Invalid sizes must return NULL
    CHECK(create_vector(0) == NULL);
    CHECK(create_vector((size_t)-1) == NULL);       // the "negative" case

    // A normal int vector
    Vector *v = create_vector(sizeof(int));
    CHECK(v != NULL);
    if (v) {
        CHECK(v->array != NULL);
        CHECK(vector_get_size(v) == 0);
        CHECK(vector_get_capacity(v) == 8);
        CHECK(v->elem_size == sizeof(int));

        // HEAP_ZERO_MEMORY: every element should start at 0
        int *arr = (int *)v->array;
        int all_zero = 1;
        for (size_t i = 0; i < vector_get_capacity(v); i++)
            if (arr[i] != 0) all_zero = 0;
        CHECK(all_zero);

        // The array should be big enough to write every slot
        for (size_t i = 0; i < vector_get_capacity(v); i++) arr[i] = (int)(i * 10);
        CHECK(arr[7] == 70);

        CHECK(destroy_vector(v) == 1);
    }

    // A vector of a larger type
    v = create_vector(sizeof(double));
    CHECK(v != NULL && v->elem_size == 8);
    if (v) {
        CHECK(destroy_vector(v) == 1);
    }
    CHECK(destroy_vector(NULL) == 0);

    // Check that values can be added to vector
    v = create_vector(sizeof(int));
    if(v){
        for (int i = 0; i < vector_get_capacity(v); i++){
            CHECK(vector_push(v, &i) == 1);
            CHECK(vector_get_size(v) == i+1);
        }
        for (int i = 0; i < vector_get_size(v); i++){
            CHECK(((int *)v->array)[i] == i);
        }
        int x = 99;
        CHECK(vector_push(v, &x) == 1);
        CHECK(vector_get_capacity(v) == 16u);
        CHECK(vector_push(NULL, &x) == 0);
        CHECK(vector_push(v, NULL) == 0);

        CHECK(destroy_vector(v) == 1);
    }
    

    v = create_vector(sizeof(long));
    if(v){
        for (int i = 0; i < 100000; i++){
            vector_push(v, &i);
        }
        CHECK(vector_get_size(v) == 100000);
        destroy_vector(v);
    }
    
    v = create_vector(sizeof(int));
    for (int i = 0; i < 10; i++) vector_push(v, &i);
    int out = -1;
    CHECK(vector_pop(v, &out) == 1 && out == 9);
    CHECK(vector_pop(v, &out) == 1 && out == 8);
    CHECK(v->size == 8);
    CHECK(vector_pop(v, NULL) == 0);
    CHECK(vector_pop(NULL, &out) == 0);
    while (v->size) vector_pop(v, &out);
    CHECK(vector_pop(v, &out) == 0);         // empty
    destroy_vector(v);

    printf("\n%d failure(s)\n", failures);
    return failures != 0;
    
    
}