.title iocs_joyget - IOCS _JOYGET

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
  SKIP_SPACE a0
  bne @f
    bsr JoygetBoth  ;引数省略時は0、1両方を取得表示
    DOS _EXIT
  @@:
  bsr ParseInt  ;ジョイスティック番号
  bsr Joyget
  DOS _EXIT


JoygetBoth:
  moveq #0,d0
  bsr Joyget
  moveq #1,d0
  bsr Joyget
  rts


Joyget:
  link a6,#-64
  lea (sp),a0
  move.l d0,d1
  IOCS _JOYGET
  bsr ToHexString$4_4

  WRITE_CRLF_NUL a0
  DOS_PRINT (sp)
  unlk a6
  rts


  DEFINE_PARSEINT ParseInt
  DEFINE_TOHEXSTRING$4_4 ToHexString$4_4


.end ProgramStart
