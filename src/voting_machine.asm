; ============================================================
;  Electronic Voting Machine Simulation  (EMU8086 / 8086 ASM)
;  Author : Md. Shahariar Mahmud
;  Course : Assembly Language
;
;  Flow   : show_candidates -> voting_loop -> show_results
;                                          -> declare_winner
;  Rules  : one vote per voter, invalid votes are rejected and
;           the SAME voter is asked again, ties list all winners.
; ============================================================

.model small
.stack 100h

.data
    ; ---------- constants ----------
    NUM_CANDIDATES equ 3
    NUM_VOTERS     equ 10

    ; ---------- candidate data (parallel arrays) ----------
    cand1  db 'Shahariar Mahmud$'
    cand2  db 'Anas Ahamed Sarker$'
    cand3  db 'Sameha Binte Chowdhury$'
    names  dw offset cand1, offset cand2, offset cand3   ; name pointers
    votes  db NUM_CANDIDATES dup(0)                      ; counters, all zero

    ; ---------- working variables ----------
    voter_num    db 1      ; current voter (1..NUM_VOTERS)
    max_votes    db 0      ; highest vote count found
    winner_count db 0      ; how many candidates share max_votes

    ; ---------- messages ----------
    newline    db 13,10,'$'
    title_msg  db '===== ELECTRONIC VOTING MACHINE =====$'
    cand_hdr   db 'Candidates:$'
    dot_msg    db '. $'
    voter_msg  db 'Voter $'
    vote_msg   db ' - Cast your vote (1-3): $'
    invalid    db 'Invalid Vote - Try Again$'
    result_hdr db '========== RESULTS ==========$'
    colon_msg  db ' : $'
    win_msg    db 'WINNER: $'
    tie_msg    db 'IT IS A TIE between:$'

.code
main proc
    mov ax, @data
    mov ds, ax

    call show_candidates
    call voting_loop
    call show_results
    call declare_winner

    mov ah, 4Ch          ; exit to DOS
    int 21h
main endp

; ------------------------------------------------------------
; show_candidates : prints "1. Name" for every candidate
; ------------------------------------------------------------
show_candidates proc
    mov ah, 09h
    lea dx, title_msg
    int 21h
    lea dx, newline
    int 21h
    lea dx, cand_hdr
    int 21h
    lea dx, newline
    int 21h

    mov si, 0
    mov cx, NUM_CANDIDATES
    sc_loop:
        mov ax, si               ; choice number = index + 1
        inc al
        call print_number

        mov ah, 09h
        lea dx, dot_msg
        int 21h

        mov bx, si
        shl bx, 1                ; names is a WORD array -> index * 2
        mov dx, names[bx]
        int 21h

        lea dx, newline
        int 21h

        inc si
        loop sc_loop
    ret
show_candidates endp

; ------------------------------------------------------------
; voting_loop : collects one valid vote from each voter
; ------------------------------------------------------------
voting_loop proc
    mov cx, NUM_VOTERS
    vl_loop:
        push cx                  ; protect loop counter from the call
        call get_vote            ; returns 0-based index in BX
        inc votes[bx]            ; tally the vote
        inc voter_num
        pop cx
        loop vl_loop
    ret
voting_loop endp

; ------------------------------------------------------------
; get_vote : prompts until a valid choice (1..NUM_CANDIDATES)
;            is entered. Returns index (choice - 1) in BX.
; ------------------------------------------------------------
get_vote proc
    retry:
        mov ah, 09h
        lea dx, newline
        int 21h
        lea dx, voter_msg
        int 21h

        mov al, voter_num
        call print_number

        mov ah, 09h
        lea dx, vote_msg
        int 21h

        mov ah, 01h              ; read one character (echoed)
        int 21h
        sub al, 48               ; ASCII -> number

        cmp al, 1
        jl  bad_vote
        cmp al, NUM_CANDIDATES
        jg  bad_vote

        dec al                   ; 1-based choice -> 0-based index
        mov bl, al
        mov bh, 0
        ret

    bad_vote:
        mov ah, 09h
        lea dx, newline
        int 21h
        lea dx, invalid
        int 21h
        jmp retry                ; same voter, turn not consumed
get_vote endp

; ------------------------------------------------------------
; show_results : prints each candidate with their vote count
; ------------------------------------------------------------
show_results proc
    mov ah, 09h
    lea dx, newline
    int 21h
    lea dx, newline
    int 21h
    lea dx, result_hdr
    int 21h
    lea dx, newline
    int 21h

    mov si, 0
    mov cx, NUM_CANDIDATES
    sr_loop:
        mov bx, si
        shl bx, 1
        mov ah, 09h
        mov dx, names[bx]
        int 21h
        lea dx, colon_msg
        int 21h

        mov al, votes[si]
        call print_number

        mov ah, 09h
        lea dx, newline
        int 21h

        inc si
        loop sr_loop
    ret
show_results endp

; ------------------------------------------------------------
; declare_winner : multi-pass max search, tie aware
;   pass 1 - find the highest count
;   pass 2 - count how many candidates have it (winner_count)
;   pass 3 - print every candidate that has it
; ------------------------------------------------------------
declare_winner proc
    ; ----- pass 1 : find maximum -----
    mov al, votes[0]
    mov si, 1
    mov cx, NUM_CANDIDATES - 1
    dw_max:
        cmp votes[si], al
        jle not_bigger           ; equal or smaller: keep current max
        mov al, votes[si]
        not_bigger:
        inc si
        loop dw_max
    mov max_votes, al

    ; ----- pass 2 : how many share the maximum? -----
    mov winner_count, 0
    mov si, 0
    mov cx, NUM_CANDIDATES
    dw_count:
        mov al, votes[si]
        cmp al, max_votes
        jne not_max
        inc winner_count
        not_max:
        inc si
        loop dw_count

    ; ----- header : single winner or tie -----
    mov ah, 09h
    lea dx, newline
    int 21h
    cmp winner_count, 1
    je  single
    lea dx, tie_msg
    int 21h
    lea dx, newline
    int 21h
    jmp dw_print
    single:
    lea dx, win_msg
    int 21h

    ; ----- pass 3 : print every candidate with max votes -----
    dw_print:
    mov si, 0
    mov cx, NUM_CANDIDATES
    dw_show:
        mov al, votes[si]
        cmp al, max_votes
        jne skip_name
        mov bx, si
        shl bx, 1
        mov ah, 09h
        mov dx, names[bx]
        int 21h
        lea dx, newline
        int 21h
        skip_name:
        inc si
        loop dw_show
    ret
declare_winner endp

; ------------------------------------------------------------
; print_number : prints the value in AL (0..99) as decimal.
;                Preserves AX, BX, DX.
; ------------------------------------------------------------
print_number proc
    push ax
    push bx
    push dx

    mov ah, 0
    aam                          ; AH = tens digit, AL = ones digit
    mov bx, ax

    cmp bh, 0
    je  ones                     ; skip leading zero
    mov dl, bh
    add dl, 48
    mov ah, 02h
    int 21h
    ones:
    mov dl, bl
    add dl, 48
    mov ah, 02h
    int 21h

    pop dx
    pop bx
    pop ax
    ret
print_number endp

end main
