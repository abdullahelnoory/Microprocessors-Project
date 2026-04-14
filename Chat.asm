.MODEL small
.STACK 100h
.data
value db 30h, "$"
rec db 0,"$"
X1 db 0 
Y1 db 0
X2 db 0 
Y2 db 13 

emptystr db 10,13,'$'
.code


Main proc

    mov ax,0600h
    mov bh,07
    mov cx,0
    mov dx,184fh
    int 10h

    mov cx,80
    mov si,1920
    line:
      mov ax,0b800h
      mov ds,ax
      mov al,'-'
      mov [si],al
      add si,2
      dec cx
      jnz line

    mov ax,@data
    mov ds,ax

    mov ah,2
    mov dx,0
    int 10h

    ; initinalize COM
    ;Set Divisor Latch Access Bit
    mov dx,3fbh 			; Line Control Register
    mov al,10000000b		;Set Divisor Latch Access Bit
    out dx,al				;Out it
    ;Set LSB byte of the Baud Rate Divisor Latch register.
    mov dx,3f8h			
    mov al,0ch			
    out dx,al

    ;Set MSB byte of the Baud Rate Divisor Latch register.
    mov dx,3f9h
    mov al,00h
    out dx,al

    ;Set port configuration
    mov dx,3fbh
    mov al,00011011b
    out dx,al

    ;Check that Data Ready from UART
    CHK:    mov dx , 3FDH		; Line Status Register
    	    in al , dx 
            AND al , 1
            JZ CHKINCHAR     ; if there is not char in uart go check for key pressed

    ;If Ready read the rec in Receive data register
            mov dx , 03F8H
            in al , dx 
            call Recieve

    CHKINCHAR:
            mov ah,2
            mov dl,X1
            mov dh,Y1
            int 10h
            mov ah,01h     ; check if key is pressed
            mov al,0
            Int 16h
            cmp al,0h
            jz CHK        ; if no key is pressed go check for uart again
            mov value,al
            mov dx , 3FDH		; Line Status Register

              sendCheck:  
                In al , dx 			;Read Line Status
                AND al , 00100000b
                JZ sendCheck

              ;If empty put the VALUE in Transmit data register
              mov dx , 3F8H		; Transmit data register
              mov al,value
              out dx , al
              cmp al,1Bh
              jz exit
              mov ah,07h
              int 21h
              cmp al,08
              jz erase
              cmp al,13
              jz newLine
              mov ah,9
              mov bh,0
              mov cx,1h
              mov bl,04h
              int 10h
              inc X1
              mov ah,2
              mov dl,X1
              mov dh,Y1
              int 10h
              cmp X1,80
              jz newLine
              ret1:  

            jmp CHK 

       
newLine:
  mov X1,0
  cmp Y1,11
  jz scroll1
  inc Y1
  ret3:
  mov ah,2
  mov dl,X1
  mov dh,Y1
  int 10h
  jmp ret1
scroll1: 
  mov ah,6 ; function 6
  mov al,1 ; scroll by 1 line
  mov bh,7 ; normal video attribute
  mov ch,0 ; upper left Y
  mov cl,0 ; upper left X
  mov dh,11 ; lower right Y
  mov dl,79 ; lower right X
  int 10h     
  jmp ret3
erase:
  call Erase1
  jmp ret1            

exit:

    mov ah, 4ch
    int 21h 

Main endp

Erase1 proc
  cmp X1,0
  jz ret4
  dec X1
  mov ah,2
  mov dl,X1
  mov dh,Y1
  int 10h
  mov al,0
  mov ah,9
  mov bh,0
  mov cx,1h
  mov bl,04h
  int 10h
  ret4:
  ret
Erase1 endp

Recieve proc
  cmp al,13
  jz newLine2
  cmp al,08
  jz erase2
  cmp al,1Bh
  jz exit
  mov ah,2
  mov dl,X2
  mov dh,Y2
  int 10h
  inc X2
  mov ah,9
  mov bh,0
  mov cx,1h
  mov bl,02h
  int 10h
  cmp X2,80
  jz newLine2
  jmp ret2
  newLine2:
    mov X2,0
    cmp Y2,24
    jz scroll2
    inc Y2
    jmp ret2
  scroll2: 
    mov ah,6 ; function 6
    mov al,1 ; scroll by 1 line
    mov bh,7 ; normal video attribute
    mov ch,13 ; upper left Y
    mov cl,0 ; upper left X
    mov dh,24 ; lower right Y
    mov dl,79 ; lower right X
    int 10h
    jmp ret2
  erase2:
    cmp X2,0
    jz ret2
    dec X2
    mov ah,2
    mov dl,X2
    mov dh,Y2
    int 10h
    mov al,0
    mov ah,9
    mov bh,0
    mov cx,1h
    mov bl,04h
    int 10h    
  ret2:
  ret
Recieve endp
end