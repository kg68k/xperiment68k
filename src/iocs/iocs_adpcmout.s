.title iocs_adpcmout - IOCS _ADPCMOUT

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
.include filesys.mac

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
  move.l d0,d7
  bpl @f
    PRINT_1LINE_USAGE 'usage: iocs_adpcmout [-m<mode>] <filename>'
    DOS _EXIT
  @@:

  bsr ReadFile
  move.l d0,d6
  bpl @f
    DOS_PRINT (strFileReadError,pc)
    move.l d6,d0
    bsr Print$4_4
    DOS_PRINT_CRLF
    DOS _EXIT
  @@:

  move d7,d1    ;再生モード
  move.l d6,d2  ;データサイズ
  lea (a0),a1   ;データアドレス
  IOCS _ADPCMOUT

  ;再生完了前にプログラムを終了するとADPCMデータが上書きされて
  ;ノイズが再生される恐れがあるので、再生完了するまで待つ
  moveq #$02,d0
  bsr AdpcmWait

  DOS _EXIT


ParseArguments:
  move.l d7,-(sp)
  move.l #0<<15+4<<8+3,d7  ;ウェイト通常、15.6kHz、パンポット左右
  1:
    SKIP_SPACE a0
    beq 8f  ;ファイル名なし
      cmpi.b #'-',(a0)
      bne 9f  ;ファイル名あり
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


;バッファを確保してファイルを読み込む
;in:  a0.l ファイル名
;out: d0.l 読み込んだサイズ(>=0)、またはエラーコード(<0)
;     a0.l バッファ(DOS _MALLOCで確保したもの)
ReadFile:
  PUSH d1-d3
  zclr OPENMODE_READ,-(sp)
  pea (a0)
  DOS _OPEN
  addq.l #6,sp
  tst.l d0
  bmi 9f
    move d0,d3  ;ファイルハンドル
    move #SEEKMODE_END,-(sp)
    clr.l -(sp)
    move d3,-(sp)
    DOS _SEEK
    addq.l #8,sp
    move.l d0,d1
    bmi 8f
      move.l d0,d2  ;ファイルサイズ
      zclr SEEKMODE_SET,-(sp)
      clr.l -(sp)
      move d3,-(sp)
      DOS _SEEK
      addq.l #8,sp
      move.l d0,d1
      bmi 8f
        move.l d2,-(sp)
        DOS _MALLOC
        addq.l #4,sp
        move.l d0,d1
        bmi 8f
          movea.l d0,a0  ;読み込みバッファ
          move.l d2,-(sp)
          pea (a0)
          move d3,-(sp)
          DOS _READ
          lea (10,sp),sp
          move.l d0,d1
          bpl 8f
            pea (a0)
            DOS _MFREE
            addq.l #4,sp
    8:
    move d3,-(sp)
    DOS _CLOSE
    addq.l #2,sp
    move.l d1,d0
  9:
  POP d1-d3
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


  DEFINE_PARSEINTWORD ParseIntWord
  DEFINE_PRINT$4_4 Print$4_4


.data

strFileReadError:
  .dc.b 'ファイル読み込みエラー: d0.l = ',0


.end ProgramStart
