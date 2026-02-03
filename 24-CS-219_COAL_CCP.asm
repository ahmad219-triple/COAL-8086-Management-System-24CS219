include 'emu8086.inc'
.model small
.stack 100h
.data
MAX_RECORDS EQU 20
filename    DB "data.dat", 0 
RECORDS     DW 100 DUP(0)  
RECORD_CNT  DW 0           
TEMP_ID     DW ?
TEMP_FAM    DW ?
TEMP_WAT    DW ?
TEMP_FLO    DW ?
TEMP_PUL    DW ?
SORT_COL    DW ?        
TOTAL_FAM   DW 0
TOTAL_WAT   DW 0
TOTAL_FLO   DW 0
TOTAL_PUL   DW 0
F_HANDLE    DW ?
MENU_TXT    DB 0Dh, 0Ah, 0Dh, 0Ah, 'RESOURCE MANAGER ', 0Dh, 0Ah
            DB '1. Add Record', 0Dh, 0Ah
            DB '2. Show Totals & Table', 0Dh, 0Ah
            DB '3. Sort Data', 0Dh, 0Ah
            DB '4. Save File', 0Dh, 0Ah
            DB '5. Update Record', 0Dh, 0Ah
            DB '6. Delete Record', 0Dh, 0Ah
            DB '7. Exit', 0Dh, 0Ah
            DB 'Choose > $'

TXT_ID      DB 0Dh, 0Ah, 'Enter Sr# (Unique): $' 
TXT_FAM     DB 0Dh, 0Ah, 'Family Members: $'
TXT_WAT     DB 0Dh, 0Ah, 'Water (L): $'
TXT_FLO     DB 0Dh, 0Ah, 'Flour (Kg): $'
TXT_PUL     DB 0Dh, 0Ah, 'Pulses (Kg): $'
TXT_UPD     DB 0Dh, 0Ah, 'Enter Sr# to UPDATE: $'
TXT_DEL     DB 0Dh, 0Ah, 'Enter Sr# to DELETE: $'
MSG_DEL_OK  DB 0Dh, 0Ah, '>> SUCCESS: Record Deleted', 0Dh, 0Ah, '$'
MSG_UPD_OK  DB 0Dh, 0Ah, '>> SUCCESS: Record Updated', 0Dh, 0Ah, '$'
ERR_NOT_FND DB 0Dh, 0Ah, '>> ERROR: Sr# Not Found!', 0Dh, 0Ah, '$'
ERR_ID      DB 0Dh, 0Ah, 'ERROR: Duplicate ID!', 0Dh, 0Ah, '$'
ERR_FULL    DB 0Dh, 0Ah, 'ERROR: Database Full!', 0Dh, 0Ah, '$'
MSG_SAVED   DB 0Dh, 0Ah, 'Saved to C:\emu8086\vdrive\C\data.dat', 0Dh, 0Ah, '$'
TXT_SORT    DB 0Dh, 0Ah, 'Sort (1=Fam, 2=Wat, 3=Flo, 4=Pul): $'
HEADER      DB 0Dh, 0Ah, 'ID   FAM  WAT  FLO  PUL', 0Dh, 0Ah, '-----------------------', 0
SPACE       DB '    ', '$' 
PRESS_KEY   DB 0Dh, 0Ah, 0Dh, 0Ah, '[Press Any Key to Return]', '$'

.code

START:
    MOV AX, @DATA
    MOV DS, AX

    MOV AX, 03h     
    INT 10h

MENU_START:
    LEA DX, MENU_TXT
    MOV AH, 09h     
    INT 21h
    
    CALL SCAN_NUM   
    
    CMP CX, 1
    JE ROUTE_ADD
    CMP CX, 2
    JE ROUTE_SHOW
    CMP CX, 3
    JE ROUTE_SORT
    CMP CX, 4
    JE ROUTE_SAVE
    CMP CX, 5
    JE ROUTE_UPD
    CMP CX, 6
    JE ROUTE_DEL
    CMP CX, 7
    JE ROUTE_EXIT
    
    JMP MENU_START

ROUTE_ADD:  JMP OP_ADD
ROUTE_SHOW: JMP OP_SHOW
ROUTE_SORT: JMP OP_SORT
ROUTE_SAVE: JMP OP_SAVE
ROUTE_UPD:  JMP OP_UPDATE
ROUTE_DEL:  JMP OP_DELETE
ROUTE_EXIT: JMP OP_EXIT

OP_ADD:
    CALL P_NL
    CMP RECORD_CNT, MAX_RECORDS
    JAE ERR_DB_FULL
    
    LEA DX, TXT_ID      
    MOV AH, 09h
    INT 21h
    CALL SCAN_NUM
    MOV TEMP_ID, CX
    
    CALL CHECK_DUP
    CMP AX, 1
    JE ERR_ID_EXIST
    
    LEA DX, TXT_FAM
    MOV AH, 09h
    INT 21h
    CALL SCAN_NUM
    MOV TEMP_FAM, CX
    
    LEA DX, TXT_WAT
    MOV AH, 09h
    INT 21h
    CALL SCAN_NUM
    MOV TEMP_WAT, CX
    
    LEA DX, TXT_FLO
    MOV AH, 09h
    INT 21h
    CALL SCAN_NUM
    MOV TEMP_FLO, CX
    
    LEA DX, TXT_PUL
    MOV AH, 09h
    INT 21h
    CALL SCAN_NUM
    MOV TEMP_PUL, CX
    
    MOV AX, RECORD_CNT
    MOV BX, 10      
    MUL BX
    MOV DI, AX      
    
    MOV AX, TEMP_ID
    MOV RECORDS[DI], AX
    MOV AX, TEMP_FAM
    MOV RECORDS[DI+2], AX
    MOV AX, TEMP_WAT
    MOV RECORDS[DI+4], AX
    MOV AX, TEMP_FLO
    MOV RECORDS[DI+6], AX
    MOV AX, TEMP_PUL
    MOV RECORDS[DI+8], AX
    
    INC RECORD_CNT
    
    CALL CLEAR_SCREEN 
    JMP MENU_START

ERR_ID_EXIST:
    LEA DX, ERR_ID
    MOV AH, 09h
    INT 21h
    CALL WAIT_KEY
    CALL CLEAR_SCREEN
    JMP MENU_START

ERR_DB_FULL:
    LEA DX, ERR_FULL
    MOV AH, 09h
    INT 21h
    CALL WAIT_KEY
    CALL CLEAR_SCREEN
    JMP MENU_START

OP_SHOW:
    CALL CLEAR_SCREEN
    LEA SI, HEADER
    CALL PRINT_STRING
    
    MOV TOTAL_FAM, 0
    MOV TOTAL_WAT, 0
    MOV TOTAL_FLO, 0
    MOV TOTAL_PUL, 0
    
    MOV CX, RECORD_CNT
    CMP CX, 0
    JE SHOW_DONE
    
    MOV SI, 0 
    
PRINT_LOOP:
    PUSH CX         
    CALL P_NL       
    
    MOV AX, RECORDS[SI]
    CALL PRINT_NUM
    LEA DX, SPACE
    MOV AH, 9
    INT 21h
    
    MOV AX, RECORDS[SI+2]
    ADD TOTAL_FAM, AX       
    CALL PRINT_NUM
    LEA DX, SPACE
    MOV AH, 9
    INT 21h
    
    MOV AX, RECORDS[SI+4]
    ADD TOTAL_WAT, AX       
    CALL PRINT_NUM
    LEA DX, SPACE
    MOV AH, 9
    INT 21h
    
    MOV AX, RECORDS[SI+6]
    ADD TOTAL_FLO, AX       
    CALL PRINT_NUM
    LEA DX, SPACE
    MOV AH, 9
    INT 21h
    
    MOV AX, RECORDS[SI+8]
    ADD TOTAL_PUL, AX       
    CALL PRINT_NUM
    
    ADD SI, 10      
    POP CX          
    LOOP PRINT_LOOP
    
SHOW_DONE:
    CALL P_NL
    PRINT '-----------------------'
    CALL P_NL
    PRINT 'TOTAL: '
    
    MOV AX, TOTAL_FAM
    CALL PRINT_NUM
    PRINT '  '
    MOV AX, TOTAL_WAT
    CALL PRINT_NUM
    PRINT '  '
    MOV AX, TOTAL_FLO
    CALL PRINT_NUM
    PRINT '  '
    MOV AX, TOTAL_PUL
    CALL PRINT_NUM
    
    LEA DX, PRESS_KEY
    MOV AH, 9
    INT 21h
    
    MOV AH, 0       
    INT 16h
    
    CALL CLEAR_SCREEN
    JMP MENU_START  

OP_SORT:
    LEA DX, TXT_SORT
    MOV AH, 09h
    INT 21h
    CALL SCAN_NUM
    
    MOV AX, CX
    MOV BX, 2
    MUL BX
    MOV SORT_COL, AX 
    
    MOV CX, RECORD_CNT
    CMP CX, 1       
    JLE OP_SHOW     
    
    DEC CX          
    
SORT_OUTER:
    PUSH CX
    MOV SI, 0       
    
    MOV CX, RECORD_CNT
    DEC CX          
    
SORT_INNER:
    MOV BX, SI
    ADD BX, SORT_COL
    
    MOV AX, RECORDS[BX]     
    MOV DX, RECORDS[BX+10]  
    
    CMP AX, DX
    JLE SKIP_SWAP           
    
    CALL SWAP_RECORDS       
    
SKIP_SWAP:
    ADD SI, 10
    LOOP SORT_INNER
    
    POP CX
    LOOP SORT_OUTER
    
    JMP OP_SHOW             

OP_SAVE:
    MOV AH, 3Ch
    LEA DX, filename
    MOV CX, 0
    INT 21h
    JC MENU_START     
    
    MOV F_HANDLE, AX
    
    MOV AH, 40h
    MOV BX, F_HANDLE
    MOV CX, 2
    LEA DX, RECORD_CNT
    INT 21h
    
    MOV AX, RECORD_CNT
    MOV CX, 10
    MUL CX
    MOV CX, AX        
    
    MOV AH, 40h
    MOV BX, F_HANDLE
    LEA DX, RECORDS
    INT 21h
    
    MOV AH, 3Eh
    MOV BX, F_HANDLE
    INT 21h
    
    LEA DX, MSG_SAVED
    MOV AH, 09h
    INT 21h
    CALL WAIT_KEY
    CALL CLEAR_SCREEN
    JMP MENU_START

OP_UPDATE:
    CALL P_NL
    LEA DX, TXT_UPD
    MOV AH, 09h
    INT 21h
    
    CALL SCAN_NUM
    MOV TEMP_ID, CX
    
    MOV CX, RECORD_CNT
    CMP CX, 0
    JE UPD_NOT_FOUND
    
    MOV SI, 0
SEARCH_UPD:
    MOV AX, RECORDS[SI]
    CMP AX, TEMP_ID
    JE FOUND_UPD
    ADD SI, 10
    LOOP SEARCH_UPD
    JMP UPD_NOT_FOUND

FOUND_UPD:
    LEA DX, TXT_FAM
    MOV AH, 09h
    INT 21h
    CALL SCAN_NUM
    MOV RECORDS[SI+2], CX
    
    LEA DX, TXT_WAT
    MOV AH, 09h
    INT 21h
    CALL SCAN_NUM
    MOV RECORDS[SI+4], CX
    
    LEA DX, TXT_FLO
    MOV AH, 09h
    INT 21h
    CALL SCAN_NUM
    MOV RECORDS[SI+6], CX
    
    LEA DX, TXT_PUL
    MOV AH, 09h
    INT 21h
    CALL SCAN_NUM
    MOV RECORDS[SI+8], CX

    LEA DX, MSG_UPD_OK
    MOV AH, 09h
    INT 21h
    CALL WAIT_KEY
    CALL CLEAR_SCREEN
    JMP MENU_START

UPD_NOT_FOUND:
    LEA DX, ERR_NOT_FND
    MOV AH, 09h
    INT 21h
    CALL WAIT_KEY
    CALL CLEAR_SCREEN
    JMP MENU_START

OP_DELETE:
    CALL P_NL
    LEA DX, TXT_DEL
    MOV AH, 09h
    INT 21h
    
    CALL SCAN_NUM
    MOV TEMP_ID, CX 
    
    MOV CX, RECORD_CNT
    CMP CX, 0
    JE DEL_NOT_FOUND
    
    MOV SI, 0   
    MOV DI, 0   
    
SEARCH_DEL:
    MOV AX, RECORDS[SI]
    CMP AX, TEMP_ID
    JE FOUND_DEL
    
    ADD SI, 10
    INC DI
    CMP DI, RECORD_CNT
    JL SEARCH_DEL
    
    JMP DEL_NOT_FOUND

FOUND_DEL:
    PUSH CX
    MOV CX, RECORD_CNT
    SUB CX, DI  
    DEC CX      
    
    CMP CX, 0
    JLE FINISH_DEL 
    
    PUSH SI 
SHIFT_LOOP:
    MOV BX, RECORDS[SI+10]
    MOV RECORDS[SI], BX
    
    MOV BX, RECORDS[SI+12]
    MOV RECORDS[SI+2], BX
    
    MOV BX, RECORDS[SI+14]
    MOV RECORDS[SI+4], BX
    
    MOV BX, RECORDS[SI+16]
    MOV RECORDS[SI+6], BX
    
    MOV BX, RECORDS[SI+18]
    MOV RECORDS[SI+8], BX
    
    ADD SI, 10 
    LOOP SHIFT_LOOP
    POP SI
    
FINISH_DEL:
    POP CX 
    DEC RECORD_CNT
    
    LEA DX, MSG_DEL_OK
    MOV AH, 09h
    INT 21h
    CALL WAIT_KEY
    CALL CLEAR_SCREEN
    JMP MENU_START

DEL_NOT_FOUND:
    LEA DX, ERR_NOT_FND
    MOV AH, 09h
    INT 21h
    CALL WAIT_KEY
    CALL CLEAR_SCREEN
    JMP MENU_START

OP_EXIT:
    MOV AH, 4Ch
    INT 21h

CHECK_DUP PROC
    PUSH CX
    PUSH SI
    PUSH BX
    
    MOV CX, RECORD_CNT
    CMP CX, 0
    JE NO_DUP
    
    MOV SI, 0
CHK_LOOP:
    MOV BX, RECORDS[SI] 
    CMP BX, TEMP_ID
    JE DUP_FOUND
    ADD SI, 10
    LOOP CHK_LOOP
    
NO_DUP:
    MOV AX, 0
    JMP CHK_EXIT
DUP_FOUND:
    MOV AX, 1
CHK_EXIT:
    POP BX
    POP SI
    POP CX
    RET
CHECK_DUP ENDP

SWAP_RECORDS PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DI
    
    MOV DI, SI
    ADD DI, 10
    MOV CX, 5        
SWAP_L:
    MOV AX, RECORDS[SI]
    MOV BX, RECORDS[DI]
    MOV RECORDS[SI], BX
    MOV RECORDS[DI], AX
    ADD SI, 2
    ADD DI, 2
    LOOP SWAP_L
    
    POP DI
    POP CX
    POP BX
    POP AX
    RET
SWAP_RECORDS ENDP

WAIT_KEY PROC
    MOV AH, 0
    INT 16h
    RET
WAIT_KEY ENDP

CLEAR_SCREEN PROC
    PUSH AX
    MOV AX, 03h
    INT 10h
    POP AX
    RET
CLEAR_SCREEN ENDP

P_NL PROC
    PUSH AX
    PUSH DX
    MOV AH, 2
    MOV DL, 0Dh
    INT 21h
    MOV DL, 0Ah
    INT 21h
    POP DX
    POP AX
    RET
P_NL ENDP

DEFINE_SCAN_NUM
DEFINE_PRINT_STRING
DEFINE_PRINT_NUM
DEFINE_PRINT_NUM_UNS

END START