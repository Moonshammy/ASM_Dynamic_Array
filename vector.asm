global create_vector, destroy_vector, vector_push, vector_pop
global vector_get_size, vector_get_capacity
extern GetProcessHeap, HeapAlloc, HeapReAlloc, HeapFree

struc Vector
    .array:     resq 1          ; pointer to first place in array; 8 byte pointer
    .size:      resq 1          ; stores the amount of elements in Vector; 8 byte pointer
    .capacity:  resq 1          ; stores the amount of space in the Vector; 8 byte pointer
    .elem_size: resq 1          ; elem_size is the data type size;  8 byte pointer
endstruc                        ; vector size is 32 bytes
Default_Capacity       equ 8    ; default array size
HEAP_ZERO_MEMORY equ 0x00000008 ; sets all values in a heap to zero

section .data

section .text
;Vector* create_vector(size_t type_size)      ; returns vector or NULL on failure
create_vector:
; prologue
    push rbx                           ; stores type_size, then vector
    push rsi                           ; stores heap handle
    sub rsp, 40                        ; windows required shadow space
    mov  rbx, rcx                      ; type_size into rbx
    test rbx, rbx                      ; test type_size > 0
    jz   .fail
    call GetProcessHeap                ; gets heap handle
    mov  rsi, rax                      ; store heap handle
; create Vector
    mov  rcx, rsi                                        ; moves heap handle into rcx register
    xor  edx, edx                                        ; no flags needed for Vector
    mov  r8d, Vector_size                                ; move vector_size into third arg
    call HeapAlloc                                       ; allocates heap for Vector
    test rax, rax                                        ; tests if HeapAlloc failed if rax = NULL
    jz   .fail
    mov  qword [rax + Vector.size], 0                    ; sets size to 0
    mov  qword [rax + Vector.capacity], Default_Capacity ; sets capacity to default
    mov  [rax + Vector.elem_size], rbx                   ; sets elem_size
    mov  rbx, rax                                        ; move vector into rbx
; create array
    mov  rcx, rsi                     ; moves heap handle into rcx register
    mov  edx, HEAP_ZERO_MEMORY        ; sets heap flag to zero the heap array
    mov  r8d, [rbx + Vector.capacity] ; set size of array
    imul r8, [rbx + Vector.elem_size] ; size * elem_size (Total bytes needed)
    jo   .fail                        ; if overflow, fail program
    call HeapAlloc                    ; create heap array
    test rax, rax                     ; tests if HeapAlloc failed if rax = NULL
    jz   .free_vector                 ; rax is NULL, jump to free vector
    mov  [rbx + Vector.array], rax    ; put our heap array into the Vector
    mov rax, rbx
    jmp  .done
.free_vector:
    mov  rcx, rsi                     ; mov heap handle into rcx
    xor  edx, edx                     ; zero flags
    mov  r8, rbx                      ; move array pointer into r8
    call HeapFree                     ; free array
.fail:
    xor eax, eax                      ; set return value to NULL
.done:
    add  rsp, 40    ; return shadow space
    pop  rsi        ; restore rsi value
    pop  rbx        ; restore rbx value
    ret             ; return
    
;int destroy_vector(Vector* v)  return 1 for success, 0 for failure
destroy_vector:
; prologue
    push rbx                        ; used to store Vector ptr
    push rsi                        ; used to store heap handle
    sub rsp, 40                     ; windows shadow space, two push require 8 bytes to be added
    mov rbx, rcx                    ; store Vector ptr in rbx
; test vector != NULL
    test rbx, rbx                   ; test if rbx == NULL
    jz .fail                        ; jumps to fail if rbx == NULL
; destroy
    call GetProcessHeap             ; get heap handle into rax
    mov rsi, rax                    ; store heap handle in non-volatile memory
; destroy array
    mov rcx, rsi                    ; put heap handle int rcx for call
    xor edx, edx                    ; zero out flags
    mov r8, [rbx + Vector.array]    ; load array to be freed
    call HeapFree                   ; free array
    test eax, eax                   ; test the HeapFree worked
    jz .fail                        ; HeapFree failed
    
; destroy vector
    mov rcx, rsi                    ; put heap handle into rcx for call
    xor edx, edx                    ; zero out flags
    mov r8, rbx                     ; move Vector ptr to arg 3
    call HeapFree                   ; free Vector
    test eax, eax                   ; test the HeapFree worked
    jz .fail                        ; HeapFree failed
    mov eax, 1                      ; set return to 1 for success
    jmp .done                       ; jump to .done to skip .fail
.fail:
    xor eax, eax                    ; zero out eax to return 0 for fail
.done:
    add rsp, 40                     ; reset rsp shadow space
    pop rsi                         ; return previous rsi value
    pop rbx                         ; return previous rbx value
    ret
    
;int vector_push(Vector* v, const void* elem) return 1 for success, 0 for failure
vector_push:
;prologue
    push rbx                         ; push for Vector ptr
    push rsi                         ; push for void* elem
    push rdi                         ; push for array
    sub  rsp, 32                     
    mov  rbx, rcx                    ; rbx = Vector ptr
    mov  rsi, rdx                    ; rsi = void* elem
; test for NULL
    test rbx, rbx                    ; ensure Vector != NULL
    jz  .fail                        ; jump to fail if Vector == NULL
    test rsi, rsi                    ; ensure elem != NULL
    jz  .fail                        ; jump to fail if elem == NULL
; check if resize needed
    mov rax, [rbx + Vector.size]     ; temporarily store size in rax
    cmp rax, [rbx + Vector.capacity] ; compare size < capacity
    jb  .push                        ; if size < capacity jump to push
.resize:
    call vector_resize
    test eax, eax
    jz   .fail
.push:
    mov  rdi, [rbx + Vector.size]      ; load size into rdi
    imul rdi, [rbx + Vector.elem_size] ; byte offset set by elem_size
    add  rdi, [rbx + Vector.array]     ; add array address, essentially array[size]
    mov  rcx, [rbx + Vector.elem_size]  ; get byte size to store correct amount of elem bytes into array
    rep  movsb                          ; mov rsi into rdi address, rcx bytes
    inc  qword [rbx + Vector.size]      ; increase size by 1
    mov  eax, 1                         ; set return value to 1 for success
    jmp  .done
.fail:   
    xor  eax, eax                    ; set return value to 0 for failure
.done:
; restore pointer and values
    add  rsp, 32                     ; restore stack pointer
    pop  rdi                         ; restore rdi value
    pop  rsi                         ; restore rsi value
    pop  rbx                         ; restore rbx value
    ret

;int vector_pop(Vector* v, void* out) return 1 on success or 0 on failure
vector_pop:
;prologue
    push rsi
    push rdi
    test rcx, rcx                     ; make sure vector is not NULL 
    jz   .fail                        ; jump if vector is NULL
    mov  rdi, rdx
    test rdi, rdi                     ; make sure out is not NULL
    jz   .fail                        ; jump if out is NULL
    mov  rsi, [rcx + Vector.size]
    test rsi, rsi                     ; make sure there is at least one value to pop
    jz   .fail
;main function
    dec qword [rcx + Vector.size]
    sub  rsi, 1                        ; size - 1 = last index
    imul rsi, [rcx + Vector.elem_size] ; size*elem = address offset
    add  rsi, [rcx + Vector.array]     ; array[i*address offset]
    mov  rcx, [rcx + Vector.elem_size]
    rep movsb
    mov rax, 1
    jmp .done
.fail:
    xor  eax, eax
.done:
    pop  rdi
    pop  rsi
    ret

;int vector_resize(Vector* v)   return 1 for success, 0 for failure
vector_resize:
; prologue
    push rbx                          ; used to store vector
    push rsi                          ; used to store new capacity
    sub  rsp, 40
    mov  rbx, rcx                     ; vector ptr into rbx
    mov  rsi, [rbx + Vector.capacity] ; mov capacity into rsi
    shl  rsi, 1                       ; capacity * 2;
    jc   .fail                        ; jump to fail if overflow

    call GetProcessHeap               ; get heap handle
    mov  rcx, rax                     ; move heap handle into first arg
    mov  edx, HEAP_ZERO_MEMORY        ; set flag so all new array values are zero in second arg
    mov  r8, [rbx + Vector.array]     ; load array ptr into third arg
    mov  r9, rsi                      ; move capacity into fourth arg
    imul r9, [rbx + Vector.elem_size] ; multiply fourth arg by type size
    jo   .fail                        ; jump if overflow
    call HeapReAlloc                  ; realloc array
    test rax, rax                     ; test HeapReAlloc was successful
    jz   .fail                        ; jump if HeapReAlloc failed

    mov  [rbx + Vector.array], rax     ; add new array to Vector
    mov  [rbx + Vector.capacity], rsi  ; double capacity size on success
    mov  eax, 1                        ; set return value to 1 for success

    jmp  .done
.fail:
    xor  eax, eax                      ; set return value to 0 for failure 
.done:
    add  rsp, 40
    pop  rsi
    pop  rbx
    ret

;size_t vector_get_size(Vector* v) return size on success or 0 on failure
vector_get_size:
    test rcx, rcx
    jz   .fail
    mov rax, [rcx + Vector.size]
    jmp  .done
.fail:
    xor rax, rax
.done:
    ret

;size_t vector_get_capacity(Vector* v) return capacity on success or 0 on failure
vector_get_capacity:
    test rcx, rcx,
    js   .fail
    mov rax, [rcx + Vector.capacity]
    jmp  .done
.fail:
    xor rax, rax
.done:
    ret