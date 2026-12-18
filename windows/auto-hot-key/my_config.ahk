;;
;; An autohotkey script that provides gtk-emacs-key-theme like keybinding on Windows
;; forked from https://github.com/usi3/emacs.ahk
;;
#Requires AutoHotkey v2.0
#SingleInstance Force
#UseHook
InstallKeybdHook()

#Include "lib\IME.ahk"

; ===========================================
; 対象アプリの定義
; ===========================================

; Emacs 風キーバインドを無効にするアプリ（キーをそのまま通す）
GroupAdd("NoEmacs", "ahk_class CASCADIA_HOSTING_WINDOW_CLASS") ; Windows Terminal
GroupAdd("NoEmacs", "ahk_exe alacritty.exe")                   ; alacritty
GroupAdd("NoEmacs", "ahk_class ConsoleWindowClass")            ; 従来のコンソール（cmd / PowerShell）

; 一部のキーだけ本来の動作を残すアプリ
GroupAdd("VSCode", "ahk_exe Code.exe")

send_key(key)
{
  SendInput(key)
  Sleep(2)
}

; ===========================================
; Emacs 風キーバインド（NoEmacs 以外のアプリ）
; ===========================================
#HotIf !WinActive("ahk_group NoEmacs")

; --- カーソル移動 ---
^b::send_key("{Left}")
^f::send_key("{Right}")
^p::send_key("{Up}")
^n::send_key("{Down}")
^a::send_key("{Home}")
^e::send_key("{End}")

; --- 選択しながら移動 ---
+^b::send_key("+{Left}")
+^f::send_key("+{Right}")
+^n::send_key("+{Down}")
+!b::send_key("+^{Left}")   ; 単語単位
+!f::send_key("+^{Right}")  ; 単語単位

; --- 編集 ---
^h::send_key("{BS}")
^m::send_key("{Enter}")
^y::send_key("^v")          ; yank (paste)
^\::send_key("^a")          ; select all

; <ctrl>k: カーソルから行末まで削除
^k::
{
  send_key("+{End}")
  Sleep(50)
  send_key("{Del}")
}

; --- 本来の Ctrl ショートカットを Alt で使う ---
!a::send_key("^a")
!b::send_key("^b")
!d::send_key("^d")
!e::send_key("^e")
!f::send_key("^f")
!i::send_key("^i")
!k::send_key("^k")
!n::send_key("^n")
!p::send_key("^p")
!u::send_key("^u")
!w::send_key("^w")
!y::send_key("^y")
!z::send_key("^z")
+!n::send_key("+^n")
+!p::send_key("+^p")
+!t::send_key("+^t")
!q::send_key("!{F4}")       ; close window

; ===========================================
; NoEmacs に加えて VS Code でも本来の動作を残すキー
; ===========================================
#HotIf !WinActive("ahk_group NoEmacs") && !WinActive("ahk_group VSCode")

^d::send_key("{Del}")
^w::send_key("^x")          ; kill region (cut)

; <ctrl>u: カーソルから行頭まで削除
^u::
{
  send_key("+{Home}")
  Sleep(50)
  send_key("{Del}")
}

#HotIf

; ===========================================
; IME 制御（全アプリ共通）
; Vim でノーマルモードに戻るときに IME をオフにする
; ===========================================
ime_off()
{
  if (IME_GET() = 1)
    IME_SET(0)
}

Esc::
{
  ime_off()
  send_key("{Esc}")
}

^[::
{
  ime_off()
  send_key("^[")
}

; ===========================================
; window control
; ===========================================

; <shfit> + Wheel for horizontal scrolling
; +WheelDown::WheelRight
; +WheelUp::WheelLeft
; <win>  + Wheel for horizontal scrolling
; #WheelDown::WheelRight
; #WheelUp::WheelLeft
