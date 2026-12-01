ORG 100H                     ; COM program: code starts at offset 100h
JMP START

; Data section
ANSWERS DB 'BBCDABADAB'      ; correct answers for 10 questions
USER_ANS DB 10 DUP(0)        ; array to store user's answers
SCORE DB 0                   ; number of correct answers (0-10)
PERCENT DB 0                 ; percentage score (0-100)
GRADE DB 0                   ; letter grade (A, B, C, D, or F)

MSG1 DB 'Quiz Program', 0DH, 0AH
     DB 'Answer with A, B, C, or D', 0DH, 0AH
     DB 'Press any key to start...', '$'

Q_PREFIX DB 0DH, 0AH, 'Q', '$'
COLON DB ': ', '$'

Q1 DB 'Capital of France?', 0DH, 0AH
   DB 'A) London  B) Paris  C) Berlin  D) Madrid', 0DH, 0AH, '$'

Q2 DB 'Red Planet?', 0DH, 0AH
   DB 'A) Venus  B) Mars  C) Jupiter  D) Saturn', 0DH, 0AH, '$'

Q3 DB '2 + 2 = ?', 0DH, 0AH
   DB 'A) 3  B) 5  C) 4  D) 6', 0DH, 0AH, '$'

Q4 DB 'Wrote Romeo and Juliet?', 0DH, 0AH
   DB 'A) Dickens  B) Twain  C) Austen  D) Shakespeare', 0DH, 0AH, '$'

Q5 DB 'Largest ocean?', 0DH, 0AH
   DB 'A) Pacific  B) Atlantic  C) Indian  D) Arctic', 0DH, 0AH, '$'

Q6 DB 'Number of continents?', 0DH, 0AH
   DB 'A) 5  B) 7  C) 6  D) 8', 0DH, 0AH, '$'

Q7 DB 'Speed of light?', 0DH, 0AH
   DB 'A) 300k km/s  B) 150k  C) 300k m/s  D) 500k', 0DH, 0AH, '$'

Q8 DB 'Symbol H?', 0DH, 0AH
   DB 'A) Helium  B) Hafnium  C) Mercury  D) Hydrogen', 0DH, 0AH, '$'

Q9 DB 'WWII ended?', 0DH, 0AH
   DB 'A) 1945  B) 1944  C) 1946  D) 1943', 0DH, 0AH, '$'

Q10 DB 'Smallest prime?', 0DH, 0AH
    DB 'A) 1  B) 2  C) 3  D) 0', 0DH, 0AH, '$'

ANS_PROMPT DB 'Answer: ', '$'
ERR_MSG DB 0DH, 0AH, 'Invalid!', 0DH, 0AH, '$'
RESULT_MSG DB 0DH, 0AH, 'Results:', 0DH, 0AH, '$'
SCORE_TXT DB 'Score: ', '$'
SLASH DB '/', '$'
PERCENT_TXT DB 0DH, 0AH, 'Percent: ', '$'
PERCENT_SIGN DB '%', 0DH, 0AH, '$'
GRADE_TXT DB 'Grade: ', '$'
DONE_MSG DB 0DH, 0AH, 'Done!', '$'

START:
    ; set up data segment (COM file uses same segment for code and data)
    MOV AX, CS
    MOV DS, AX

    ; display welcome message
    LEA DX, MSG1
    MOV AH, 09H
    INT 21H

    ; wait for user to press any key
    MOV AH, 01H
    INT 21H

    ; initialize loop for 10 questions
    MOV CX, 10
    MOV SI, 0              ; SI is index into arrays (0-9)

QUIZ_LOOP:
    PUSH CX                 ; save loop counter

    ; display "Q" prefix
    LEA DX, Q_PREFIX
    MOV AH, 09H
    INT 21H

    ; calculate and display question number (1-10)
    ; question number = 11 - CX (when CX=10, Q#=1; when CX=1, Q#=10)
    MOV AL, 11
    SUB AL, CL
    CMP AL, 10              ; question 10 needs two digits
    JNE ONE_DIGIT
    MOV DL, '1'             ; print the '1' of "10"
    MOV AH, 02H
    INT 21H
    MOV AL, 0               ; then print '0' below
ONE_DIGIT:
    ADD AL, '0'             ; convert to ASCII
    MOV DL, AL
    MOV AH, 02H
    INT 21H

    ; display colon
    LEA DX, COLON
    MOV AH, 09H
    INT 21H

    ; display the question text (subroutine uses SI as question index)
    CALL SHOW_QUESTION

    ; get validated answer from user (returns in AL)
    CALL GET_INPUT

    ; save answer to USER_ANS array using indexed addressing
    LEA BX, USER_ANS        ; base address of array
    ADD BX, SI              ; add index
    MOV [BX], AL            ; store answer
    INC SI                  ; move to next index

    POP CX
    LOOP QUIZ_LOOP          ; loop until all 10 questions asked

    ; compare user answers with correct answers
    MOV CX, 10              ; loop counter
    MOV SI, 0               ; array index
    MOV BL, 0               ; score counter

GRADE_LOOP:
    ; get user's answer for this question
    LEA DI, USER_ANS        ; load base address
    ADD DI, SI              ; add index
    MOV AL, [DI]            ; get user answer

    ; get correct answer for this question
    LEA DI, ANSWERS         ; load base address
    ADD DI, SI              ; add index
    MOV DL, [DI]            ; get correct answer

    ; compare answers
    CMP AL, DL
    JNE NEXT_QUESTION       ; if not equal, skip increment
    INC BL                  ; if equal, increment score

NEXT_QUESTION:
    INC SI                  ; move to next question
    LOOP GRADE_LOOP

    ; store score
    MOV [SCORE], BL

    ; calculate percentage (score * 10)
    MOV AL, BL              ; load score
    MOV AH, 0               ; clear high byte
    MOV BL, 10              ; multiplier
    MUL BL                  ; AL = score * 10
    MOV [PERCENT], AL       ; store percentage

    ; determine letter grade based on percentage
    MOV AL, [PERCENT]
    CMP AL, 90
    JGE GRADE_A
    CMP AL, 80
    JGE GRADE_B
    CMP AL, 70
    JGE GRADE_C
    CMP AL, 60
    JGE GRADE_D
    ; less than 60, so grade F
    MOV BYTE PTR [GRADE], 'F'
    JMP SHOW_RESULTS

GRADE_A:
    MOV BYTE PTR [GRADE], 'A'
    JMP SHOW_RESULTS
GRADE_B:
    MOV BYTE PTR [GRADE], 'B'
    JMP SHOW_RESULTS
GRADE_C:
    MOV BYTE PTR [GRADE], 'C'
    JMP SHOW_RESULTS
GRADE_D:
    MOV BYTE PTR [GRADE], 'D'

SHOW_RESULTS:
    ; display results header
    LEA DX, RESULT_MSG
    MOV AH, 09H
    INT 21H

    ; display score (format: X/10)
    LEA DX, SCORE_TXT
    MOV AH, 09H
    INT 21H

    ; convert score to ASCII and display
    MOV AL, [SCORE]
    MOV AH, 0               ; clear high byte for division
    MOV BL, 10              ; divisor
    DIV BL                  ; AL = tens digit, AH = ones digit

    ; display tens digit if not zero
    CMP AL, 0
    JE SKIP_TENS
    ADD AL, '0'             ; convert to ASCII
    MOV DL, AL
    PUSH AX                 ; save AX (AH has ones digit)
    MOV AH, 02H
    INT 21H
    POP AX

SKIP_TENS:
    ; display ones digit
    MOV AL, AH              ; get ones digit
    ADD AL, '0'             ; convert to ASCII
    MOV DL, AL
    MOV AH, 02H
    INT 21H

    ; display "/10"
    LEA DX, SLASH
    MOV AH, 09H
    INT 21H
    MOV DL, '1'
    MOV AH, 02H
    INT 21H
    MOV DL, '0'
    MOV AH, 02H
    INT 21H

    ; display percentage
    LEA DX, PERCENT_TXT
    MOV AH, 09H
    INT 21H

    MOV AL, [PERCENT]
    CMP AL, 100             ; check if 100%
    JE SHOW_100

    ; convert percentage to ASCII (two digits)
    MOV AH, 0
    MOV BL, 10
    DIV BL                  ; AL = tens, AH = ones

    ; display tens digit if not zero
    CMP AL, 0
    JE SKIP_TENS_PERCENT
    ADD AL, '0'
    MOV DL, AL
    PUSH AX
    MOV AH, 02H
    INT 21H
    POP AX

SKIP_TENS_PERCENT:
    ; display ones digit
    MOV AL, AH
    ADD AL, '0'
    MOV DL, AL
    MOV AH, 02H
    INT 21H
    JMP SHOW_PERCENT_SIGN

SHOW_100:
    ; special case: display "100"
    MOV DL, '1'
    MOV AH, 02H
    INT 21H
    MOV DL, '0'
    MOV AH, 02H
    INT 21H
    MOV DL, '0'
    MOV AH, 02H
    INT 21H

SHOW_PERCENT_SIGN:
    ; display "%" symbol
    LEA DX, PERCENT_SIGN
    MOV AH, 09H
    INT 21H

    ; display letter grade
    LEA DX, GRADE_TXT
    MOV AH, 09H
    INT 21H
    MOV DL, [GRADE]
    MOV AH, 02H
    INT 21H

    ; display done message
    LEA DX, DONE_MSG
    MOV AH, 09H
    INT 21H

    ; exit to DOS
    MOV AH, 4CH
    INT 21H

; Subroutine: SHOW_QUESTION
; Input: SI contains question index (0-9)
; Output: displays the question text on screen
SHOW_QUESTION:
    PUSH AX                 ; save registers
    PUSH DX
    
    ; select which question to display based on index
    CMP SI, 0
    JE DISPLAY_Q1
    CMP SI, 1
    JE DISPLAY_Q2
    CMP SI, 2
    JE DISPLAY_Q3
    CMP SI, 3
    JE DISPLAY_Q4
    CMP SI, 4
    JE DISPLAY_Q5
    CMP SI, 5
    JE DISPLAY_Q6
    CMP SI, 6
    JE DISPLAY_Q7
    CMP SI, 7
    JE DISPLAY_Q8
    CMP SI, 8
    JE DISPLAY_Q9
    ; must be 9, so display Q10
    JMP DISPLAY_Q10

DISPLAY_Q1:
    LEA DX, Q1
    JMP PRINT_QUESTION
DISPLAY_Q2:
    LEA DX, Q2
    JMP PRINT_QUESTION
DISPLAY_Q3:
    LEA DX, Q3
    JMP PRINT_QUESTION
DISPLAY_Q4:
    LEA DX, Q4
    JMP PRINT_QUESTION
DISPLAY_Q5:
    LEA DX, Q5
    JMP PRINT_QUESTION
DISPLAY_Q6:
    LEA DX, Q6
    JMP PRINT_QUESTION
DISPLAY_Q7:
    LEA DX, Q7
    JMP PRINT_QUESTION
DISPLAY_Q8:
    LEA DX, Q8
    JMP PRINT_QUESTION
DISPLAY_Q9:
    LEA DX, Q9
    JMP PRINT_QUESTION
DISPLAY_Q10:
    LEA DX, Q10

PRINT_QUESTION:
    ; display the question string
    MOV AH, 09H
    INT 21H
    
    POP DX                  ; restore registers
    POP AX
    RET                     ; return to caller

; Subroutine: GET_INPUT
; Input: none
; Output: AL contains validated answer ('A', 'B', 'C', or 'D')
; This subroutine loops until valid input is received
GET_INPUT:
    PUSH DX                 ; save register
    
INPUT_LOOP:
    ; prompt user for answer
    LEA DX, ANS_PROMPT
    MOV AH, 09H
    INT 21H

    ; read a single character from keyboard
    MOV AH, 01H
    INT 21H                 ; character read into AL

    ; convert lowercase to uppercase if needed
    CMP AL, 'a'
    JL VALIDATE_INPUT       ; if less than 'a', skip conversion
    CMP AL, 'z'
    JG VALIDATE_INPUT       ; if greater than 'z', skip conversion
    SUB AL, 32              ; convert to uppercase (difference is 32)

VALIDATE_INPUT:
    ; check if input is valid (A, B, C, or D)
    CMP AL, 'A'
    JE INPUT_OK
    CMP AL, 'B'
    JE INPUT_OK
    CMP AL, 'C'
    JE INPUT_OK
    CMP AL, 'D'
    JE INPUT_OK

    ; input is invalid, show error and try again
    LEA DX, ERR_MSG
    MOV AH, 09H
    INT 21H
    JMP INPUT_LOOP          ; loop back to get new input

INPUT_OK:
    POP DX                  ; restore register
    RET                     ; return with valid answer in AL