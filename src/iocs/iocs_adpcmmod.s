.title iocs_adpcmmod - IOCS _ADPCMMOD

;This file is part of Xperiment68k
;Copyright (C) 2026 TcbnErik
;
;This program is free software: you can redistribute it and/or modify
;it under the terms of the GNU General Public License as published by
;the Free Software Foundation, either version 3 of the License, or
;(at your option) any later version.
;
;This program is distributed in the hope that it will be useful,
;but WITHOUT ANY WARRANTY; without even the implied warranty of
;MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;GNU General Public License for more details.
;
;You should have received a copy of the GNU General Public License
;along with this program.  If not, see <https://www.gnu.org/licenses/>.

.include macro.mac

.include xputil.mac


.cpu 68000
.text

ProgramStart:
  lea (1,a2),a0
  bsr ParseArguments
  tst.l d0
  beq @f
    PRINT_1LINE_USAGE 'usage: iocs_adpcmmod <mode> (or -s<str>)'
    DOS _EXIT
  @@:
  IOCS _ADPCMMOD
  bsr Print$8
  DOS_PRINT_CRLF

  DOS _EXIT


ParseArguments:
  moveq #0,d1
  SKIP_SPACE a0
  beq 8f
    cmpi.b #'-',(a0)
    beq @f
      bsr ParseInt  ;数値による指定
      move.l d0,d1
      moveq #0,d0
      bra 9f
    @@:
    addq.l #1,a0
    cmpi.b #'s',(a0)+
    bne 8f
      bra 1f  ;-s<str> 文字列による指定
      @@:     ;文字数チェックは省略している
        lsl.l #8,d1
        move.b (a0)+,d1
        1:
        tst.b (a0)
      bne @b
      moveq #0,d0
      bra 9f
  8:
    moveq #-1,d0
  9:
  rts


  DEFINE_PARSEINT ParseInt
  DEFINE_PRINT$8 Print$8


.end ProgramStart
