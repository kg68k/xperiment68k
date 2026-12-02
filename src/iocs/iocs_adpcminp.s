.title iocs_adpcminp - IOCS _ADPCMINP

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
  lea (16,a0),a0
  suba.l a0,a1
  movem.l a0-a1,-(sp)
  DOS _SETBLOCK
  addq.l #8,sp

  lea (1,a2),a0
  bsr ParseArguments
  move.l d1,d2  ;バッファサイズ
  move.l d0,d1  ;録音モード
  bpl @f
    PRINT_1LINE_USAGE 'usage: iocs_adpcminp [-m<mode>] <size>'
    DOS _EXIT
  @@:

  move.l d2,-(sp)
  DOS _MALLOC
  move.l d0,(sp)+
  bpl @f
    FATAL_ERROR 'メモリが足りません。'
  @@:
  movea.l d0,a1  ;バッファアドレス

  IOCS _ADPCMINP

  ;録音完了前にプログラムを終了すると解放されたバッファにADPCMデータが
  ;書き込まれてメモリ内容が破壊される恐れがあるので、録音完了するまで待つ
  moveq #$04,d0
  bsr AdpcmWait

  DOS _EXIT


ParseArguments:
  move.l d7,-(sp)
  move.l #0<<15+4<<8+3,d7  ;ウェイト通常、15.6kHz、パンポット左右
  1:
    SKIP_SPACE a0
    beq 8f  ;サイズなし
      cmpi.b #'-',(a0)
      beq @f
        bsr ParseInt  ;<size> サイズあり
        move.l d0,d1
        bra 9f
      @@:
      addq.l #1,a0
      cmpi.b #'m',(a0)+
      bne 8f
        bsr ParseIntWord  ;-m<mode>
        move d0,d7
        bra 1b
    8:
    moveq #-1,d7
  9:
  move.l d7,d0
  move.l (sp)+,d7
  rts


AdpcmWait:
  PUSH d1/a1
  move.l d0,d1
  IOCS _ADPCMSNS
  cmp.l d1,d0
  bne 9f  ;すでに終了しているならメッセージは出さない
    lea (strAdpcmWait,pc),a1
    IOCS _B_PRINT
    @@:
      IOCS _ADPCMSNS
      cmp.l d1,d0
    beq @b
    lea (strAdpcmDone,pc),a1
    IOCS _B_PRINT
  9:
  POP d1/a1
  rts

strAdpcmWait: .dc.b 'wait...',0
strAdpcmDone: .dc.b ' done.',CR,LF,0
.even


  DEFINE_PARSEINT ParseInt
  DEFINE_PARSEINTWORD ParseIntWord


.end ProgramStart
