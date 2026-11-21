.title iocs_alarmmod - IOCS _ALARMMOD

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
  move.l #2,d1  ;引数省略時は現在の状態を取得
  lea (1,a2),a0
  SKIP_SPACE a0
  beq @f
    bsr ParseInt
    move.l d0,d1
  @@:
  IOCS _ALARMMOD
  bsr Print$8
  DOS_PRINT_CRLF

  DOS _EXIT


  DEFINE_PARSEINT ParseInt
  DEFINE_PRINT$8 Print$8


.end ProgramStart
