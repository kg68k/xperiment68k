.title envcapacity - print environment capacity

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
  cmpa.l #-1,a3
  bne @f
    lea (strNoEnvBuffer,pc),a0  ;環境変数領域が確保されていない
    bra Fatal
  @@:
  bsr GetEnvCapacity
  bsr PrintEnvCapacity
  DOS _EXIT


PrintEnvCapacity:
  link a6,#-64
  lea (sp),a0

  lea (strCapacity,pc),a1
  STRCPY a1,a0,-1
  bsr ToDecString
  lea (strUsed,pc),a1
  STRCPY a1,a0,-1
  move.l d1,d0
  bsr ToDecString

  WRITE_CRLF_NUL a0
  DOS_PRINT (sp)
  unlk a6
  rts


GetEnvCapacity:
  lea (a3),a0
  move.l (a0)+,d0  ;環境変数領域のサイズ
  bra 1f
  @@:
    STREND a0,+1
  1:
  tst.b (a0)
  bne @b
  addq.l #1,a0  ;変数列の終端を示す$00も数える
  move.l a0,d1
  sub.l a3,d1  ;領域サイズ+変数列+終端$00の合計
  rts


  DEFINE_FATAL Fatal
  DEFINE_TODECSTRING ToDecString


.data

strNoEnvBuffer: .dc.b '環境変数領域が確保されていません。',CR,LF,0

strCapacity: .dc.b 'capacity: ',0
strUsed:     .dc.b ', used: ',0


.end ProgramStart
