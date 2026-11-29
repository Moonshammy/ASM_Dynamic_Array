Assembly Compiler: NASM version 2.16.03
C Compiler:        GCC version 15.2.0
System:            Windows 11
CPU:               AMD

This project was created to learn both the underlying architecture of how data is moved, 
and to get a grasp on how Assembly, and specifically x86, works. This code is not intended to be optimized
or work as a vector. 

Vector* create_vector(size_t type_size):
    This is a vector that takes a generic data type. It requires a size_t > 0 to properly allocate space.
Other functions cannot check the size of any void* data that is passed through, as any data that is passed is of
N size, and N size is only known by the type_size given in this function. 

int destroy_vector(Vector* v):
    This frees the vector from the heap. It frees both the array and Vector struct, requiring nothing else from the
user. It will return 1 when the data has been successfully freed. If it returns 0, that means there was an error
freeing the data.

int vector_push(Vector* v, const void* elem):
    This function takes an elem or data, and adds it to the end of the stack. If the size of the array is equal to
the capacity, it will call vector_resize() in order to realloc and double the capacity of the Vector. 
If there is an error pushing the elem, it will return 0.

int vector_pop(Vector* v, void* out):
    Removes the last end of the array and puts the elme into out. The size is subtracted by 1. 
returns 0 on failure, 1 on success.

int vector_resize(Vector* v):
    Doubles the capacity of the vector. Will fail on overflow or inability to realloc.
returns 0 on failure, 1 on success.

