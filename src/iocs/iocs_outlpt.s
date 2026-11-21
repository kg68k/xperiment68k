.title iocs_outlpt - IOCS _OUTLPT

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
    PRINT_1LINE_USAGE 'usage: iocs_outlpt <data>'
    DOS _EXIT
  @@:
  bsr ParseInt
  move.l d0,d1
  IOCS _OUTLPT
  bsr Print$8
  DOS_PRINT_CRLF

  DOS _EXIT


  DEFINE_PARSEINT ParseInt
  DEFINE_PRINT$8 Print$8


.end ProgramStart
