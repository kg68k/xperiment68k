.title iocs_alarmget - IOCS _ALARMGET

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
  IOCS _ALARMGET
  bsr PrintResult
  DOS _EXIT


PrintResult:
  link a6,#-128
  lea (sp),a0
  lea (strD0Equ,pc),a1
  STRCPY a1,a0,-1
  bsr ToHexString$4_4  ;d0.l = 処理アドレス
  WRITE_CRLF a0

  lea (strD1Equ,pc),a1
  STRCPY a1,a0,-1
  move.l d1,d0
  bsr ToHexString$4_4  ;d1.l = アラーム時間
  WRITE_CRLF a0

  lea (strD2Equ,pc),a1
  STRCPY a1,a0,-1
  move.l d2,d0
  bsr ToHexString$4_4  ;d2.l = 電源オフまでの時間
  WRITE_CRLF_NUL a0

  DOS_PRINT (sp)
  unlk a6
  rts


  DEFINE_TOHEXSTRING$4_4 ToHexString$4_4


.data

strD0Equ: .dc.b 'd0.l = ',0
strD1Equ: .dc.b 'd1.l = ',0
strD2Equ: .dc.b 'd2.l = ',0


.end ProgramStart
