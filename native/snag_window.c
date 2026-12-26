/* snag_window.dll: stops the Alt key from opening the game window's system menu (Alt+Space, or
 * Alt / F10 and then another key), which Windows does by itself and GameMaker can't turn off.
 * Alt+F4 and a click on the window's icon still work.
 *
 * Used by window_alt_menu_off (scripts/scr_util). To build it again, from this folder
 * (64-bit MinGW gcc; it needs nothing but Windows itself):
 *
 *   gcc -O2 -s -shared -nostdlib -e DllMain -o ../snag_window.dll snag_window.c -luser32 -lkernel32
 */
#define UNICODE
#define WIN32_LEAN_AND_MEAN
#include <windows.h>

static HWND    hooked;
static WNDPROC old_proc;

static LRESULT CALLBACK snag_proc(HWND w, UINT msg, WPARAM wp, LPARAM lp)
{
    /* The low four bits of a WM_SYSCOMMAND are Windows' own. SC_KEYMENU: a menu opened by key. */
    if (msg == WM_SYSCOMMAND && (wp & 0xFFF0) == SC_KEYMENU) return 0;
    return CallWindowProcW(old_proc, w, msg, wp, lp);
}

static BOOL CALLBACK find_window(HWND w, LPARAM out)
{
    DWORD pid = 0;
    WCHAR name[32];
    GetWindowThreadProcessId(w, &pid);
    if (pid != GetCurrentProcessId()) return TRUE;
    if (!GetClassNameW(w, name, 32) || lstrcmpW(name, L"YYGameMakerYY") != 0) return TRUE;
    *(HWND *)out = w;
    return FALSE;
}

/* 1 once the game's window ignores the menu keys (calling it again is harmless), 0 if the
 * window wasn't found. */
__declspec(dllexport) double snag_alt_menu_off(void)
{
    HWND w = NULL;
    LONG_PTR old;
    EnumWindows(find_window, (LPARAM)&w);
    if (!w) return 0;
    if (w == hooked) return 1;
    old = GetWindowLongPtrW(w, GWLP_WNDPROC);
    if (!old) return 0;
    old_proc = (WNDPROC)old;
    if (!SetWindowLongPtrW(w, GWLP_WNDPROC, (LONG_PTR)snag_proc)) return 0;
    hooked = w;
    return 1;
}

BOOL WINAPI DllMain(HINSTANCE dll, DWORD why, LPVOID reserved)
{
    (void)dll; (void)why; (void)reserved;
    return TRUE;
}
