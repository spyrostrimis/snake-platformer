/// Touch controls, for phones and tablets: a stick under the left thumb, buttons under the right one,
/// and menus that can be tapped. In a game the whole right half of the screen is buttons: a tap there
/// presses the nearest one. Boost: JUMP, and swipe from it (up for Peto's rocket, right for the rest);
/// roll: double tap the stick, and push it sideways the second time. They show on Android and iOS, and in
/// the browser version on phones and tablets; on a computer F9 switches
/// them on and off to try them with the mouse (which is one finger).
///
/// The rest of the game hardly knows: read_controls() adds touch_play() to a player's controls, and
/// the menus ask touch_key("ok"), touch_key("back")... next to their keys. touch_step() runs once a
/// step, at the top of obj_game's Step; touch_draw() at the end of its Draw GUI.
/// Everything here is in the HUD's 640 x 360. (The black bars at the sides of a wide phone are
/// outside it, below 0 and over 640, and count too.)

#macro TOUCH_FINGERS 5
#macro TOUCH_STICK_R 44         // how far the stick's knob goes from its middle
#macro TOUCH_STICK_DEAD 12      // ... and how far before the snake moves
#macro TOUCH_SWIPE 28           // a swipe goes at least this far...
#macro TOUCH_SWIPE_T 10         // ... within this many steps
#macro TOUCH_TAP_T 14           // a tap is no longer than this...
#macro TOUCH_TWICE_T 20         // ... and the next touch comes within this many steps, for a double tap

/// Sets it up (obj_game's Create, before anything asks).
function touch_init()
{
    global.touch =
    {
        on: touch_device(),
        mode: "menu",           // play | paused | menu | keys (a code to type) | tap (a tap anywhere goes on)
        key: "",                // the menu key tapped this step: ok, back, up, down, left, right, pause, quit, skip
        queue: [],              // the keys still to come, one a step (a tap on a list walks to its item)
        items: [],              // the tappable items the last frame drew (touch_item)
        fingers: [],
        stick: undefined,       // the finger on the stick
        tap_t: 1000,            // steps since the stick was last tapped (for a double tap)
        play: touch_no_controls(),
        q_down: false,          // Q is being pressed for the player (see touch_step)
        char: "",               // the letter tapped this step, on the keys of a room code or an IP
        typed: "",              // keyboard_string as the game left it (see touch_text)
    };
    for (var _i = 0; _i < TOUCH_FINGERS; _i++) array_push(global.touch.fingers, { down: false, x: 0, y: 0, x0: 0, y0: 0, t: 0, role: "", far: false, twice: false, trail: [] });
    // (Or GameMaker makes every quick second tap a click of the right button, and the game misses it.)
    if (touch_device()) device_mouse_dbclick_enable(false);
}

/// True on phones and tablets: Android, iPhone and iPad, also in their browsers.
function touch_device() { return os_type == os_android || os_type == os_ios || (web_build() && touch_browser()); }

/// The browser version: true if the browser is on a phone or tablet. os_browser and os_device say
/// nothing there (-1), so the web page tells us, with "touch=1" (an iPad's browser says it's a Mac's,
/// and only the page can see its touch screen). On any other page, the runner's own guess has to do.
function touch_browser()
{
    static _is = undefined;
    if (!is_undefined(_is)) return _is;
    _is = false;
    for (var _i = 1; _i <= parameter_count(); _i++) if (parameter_string(_i) == "touch=1") _is = true;
    if (!_is)
    {
        var _info = os_get_info();
        if (_info != -1)
        {
            _is = (_info[? "mobile"] ?? 0) > 0;
            ds_map_destroy(_info);
        }
    }
    return _is;
}

/// True while the touch controls show.
function touch_on() { return global.touch.on; }

/// True if menu key _k was tapped this step.
function touch_key(_k) { return global.touch.key == _k; }

/// No controls pressed, as read_controls gives them.
function touch_no_controls()
{
    return { left: false, right: false, down: false, jump_pressed: false, jump_held: false, tongue: false, tongue_held: false, roll_held: false, boost: false, parry: false };
}

/// Adds what the thumbs do to the controls _c of key set _set (only player 1's), and gives them back.
function touch_play(_c, _set)
{
    if (!global.touch.on || _set != "p1") return _c;
    var _p = global.touch.play;
    var _names = variable_struct_get_names(_p);
    for (var _i = 0; _i < array_length(_names); _i++) if (_p[$ _names[_i]]) _c[$ _names[_i]] = true;
    return _c;
}

/// Finger _d now: { down, land (it came down in this step, maybe after lifting in it too), x, y }.
function touch_finger(_d)
{
    var _land = device_mouse_check_button_pressed(_d, mb_left);
    return { down: _land || device_mouse_check_button(_d, mb_left), land: _land, x: device_mouse_x_to_gui(_d) / 2, y: device_mouse_y_to_gui(_d) / 2 };
}

/// What the screen is for just now (obj_game).
function touch_mode()
{
    switch (state)
    {
        case "play":   return "play";
        case "online": return (online_mode == "type" || online_mode == "type_ip") ? "keys" : "menu";
        case "paused": return (net_mode == "" || net_pause_me) ? "paused" : "waiting";
        case "clear":
        case "gameover":
        case "victory":
        case "netlost": return "tap";
        case "xword":  return touch_event_mode(xmas.contest);
        case "xrace":  return touch_event_mode(xmas.race);
        case "xsnow":  return touch_event_mode(xmas.duel);
        case "xgods":  return touch_event_mode(xmas.heist);
        case "xskate": return touch_event_mode(xmas.skate);
    }
    return "menu";
}

/// The same in one of the Hiss-mas Games.
function touch_event_mode(_ev)
{
    if (!is_struct(_ev) || !is_undefined(_ev[$ "howto"]) || _ev[$ "phase"] == "over") return "menu";
    return (_ev[$ "paused"] == true) ? "paused" : "play";
}

/// The round buttons of mode _mode: { name, x, y, r, text }.
function touch_buttons(_mode)
{
    switch (_mode)
    {
        case "play":
            return [
                { name: "jump",   x: 578, y: 284, r: 42, text: "JUMP" },
                { name: "tongue", x: 484, y: 312, r: 32, text: "TONGUE" },
                { name: "parry",  x: 598, y: 196, r: 24, text: "PARRY" },
                { name: "pause",  x: 320, y: 56,  r: 14, text: "" },
            ];
        case "paused":
        case "waiting":
            var _b = [{ name: "quit", x: 440, y: 270, r: 34, text: "QUIT" }];
            if (_mode == "paused")
            {
                array_push(_b, { name: "pause", x: 200, y: 270, r: 34, text: "PLAY" });
                // (Skipping a level is for the main game: alone, or as the host.)
                if (state == "paused" && net_mode != "client") array_push(_b, { name: "skip", x: 320, y: 270, r: 34, text: "SKIP" });
            }
            return _b;
        case "menu":
            // (The title menu is a plain list: its items are tapped themselves.)
            if (state == "title" && menu_page == "main") return [];
            var _m = [{ name: "ok", x: 590, y: 300, r: 30, text: "OK" }, { name: "back", x: 42, y: 34, r: 24, text: "BACK" },
                      { name: "left", x: 26, y: 290, r: 18, text: "" }, { name: "right", x: 98, y: 290, r: 18, text: "" }];
            // (Pages that only go sideways have no up and down.)
            if (state != "title" || !array_contains(["solo", "local", "words"], menu_page))
                array_push(_m, { name: "up", x: 62, y: 256, r: 18, text: "" }, { name: "down", x: 62, y: 324, r: 18, text: "" });
            return _m;
        case "keys":
            return [{ name: "ok", x: 594, y: 300, r: 30, text: "OK" }, { name: "del", x: 594, y: 216, r: 26, text: "DELETE" }, { name: "back", x: 42, y: 34, r: 24, text: "BACK" }];
    }
    return [];
}

/// The keys for typing a room code (only the characters codes use) or an IP: { ch, x, y, w, h },
/// x and y being the middle (obj_game).
function touch_keys()
{
    var _ip = online_mode == "type_ip";
    var _chars = _ip ? "123456789.0" : NET_CODE_CHARS;
    var _cols = _ip ? 3 : 8, _dx = _ip ? 76 : 56, _dy = 48;
    var _ks = [];
    for (var _i = 0; _i < string_length(_chars); _i++)
        array_push(_ks, { ch: string_char_at(_chars, _i + 1), x: 320 + (_i mod _cols - (_cols - 1) / 2) * _dx, y: 170 + (_i div _cols) * _dy, w: _dx - 6, h: _dy - 6 });
    return _ks;
}

/// The key at (_x, _y), or "". There are no gaps between them for a thumb to miss.
function touch_char_at(_x, _y)
{
    var _ks = touch_keys();
    for (var _i = 0; _i < array_length(_ks); _i++)
        if (abs(_x - _ks[_i].x) <= _ks[_i].w / 2 + 3 && abs(_y - _ks[_i].y) <= _ks[_i].h / 2 + 3) return _ks[_i].ch;
    return "";
}

/// The text being typed: _now is what there is so far. From the keyboard, or from the keys on the
/// screen. (keyboard_string alone won't do: a phone need not keep what is written to it.)
function touch_text(_now)
{
    var _t = global.touch;
    if (!_t.on) return keyboard_string;
    if (_t.char != "") return _now + _t.char;
    if (_t.key == "del") return string_copy(_now, 1, string_length(_now) - 1);
    return (keyboard_string != _t.typed) ? keyboard_string : _now;
}

/// Leaves the text, tidied up, for the next step.
function touch_text_set(_text)
{
    keyboard_string = _text;
    global.touch.typed = keyboard_string;
}

/// The name of the button at (_x, _y), or "". A little bigger than it looks, for thumbs.
function touch_button_at(_mode, _x, _y)
{
    var _bs = touch_buttons(_mode), _best = "", _near = 1000;
    for (var _i = 0; _i < array_length(_bs); _i++)
    {
        var _d = point_distance(_x, _y, _bs[_i].x, _bs[_i].y) - _bs[_i].r;
        if (_d < 8 && _d < _near) { _near = _d; _best = _bs[_i].name; }
    }
    return _best;
}

/// The button for a tap at (_x, _y) in a game: the nearest one, as the whole right half is theirs.
function touch_play_button(_x, _y)
{
    var _bs = touch_buttons("play"), _best = "", _near = 10000;
    for (var _i = 0; _i < array_length(_bs); _i++)
    {
        if (_bs[_i].name == "pause") continue;
        var _d = point_distance(_x, _y, _bs[_i].x, _bs[_i].y) - _bs[_i].r;
        if (_d < _near) { _near = _d; _best = _bs[_i].name; }
    }
    return _best;
}

/// True if this player's boost is Peto's rocket: a swipe up. (In the Hiss-mas Games both snakes are alike: right.)
function touch_boost_up()
{
    with (obj_game)
    {
        if (array_contains(["xword", "xrace", "xsnow", "xgods", "xskate"], state)) return false;
        if (state == "play" && array_length(pl) > 0) return pl[(net_mode == "") ? 0 : min(my_pid, array_length(pl) - 1)].skin.boost == "up";
        return snakes[character].boost == "up";
    }
    return false;
}

/// True in the races of the Hiss-mas Games, where the boost is the Down key, held (obj_game).
function touch_boost_down() { return state == "xrace" || (state == "xskate" && is_struct(xmas.skate) && !xmas.skate.rules.hockey); }

/// Makes the item _i of a list on the screen tappable, in the box given (call it while drawing).
/// _sel is the item chosen now. A tap goes there and then does _then ("ok", or "" to only choose it).
function touch_item(_x1, _y1, _x2, _y2, _i, _sel, _then = "ok")
{
    if (global.touch.on) array_push(global.touch.items, { x1: _x1, y1: _y1, x2: _x2, y2: _y2, i: _i, sel: _sel, after: _then });
}

/// A finger that has just landed: what it is for, until it lifts (obj_game).
function touch_land(_f, _d)
{
    var _t = global.touch;
    var _b = touch_button_at(_t.mode, _f.x, _f.y);
    _f.role = "none";
    if (_t.mode == "play")
    {
        if (_b == "pause") { _t.key = "pause"; return; }
        if (_f.y < 90) return;
        if (_f.x < 300)
        {
            if (!is_undefined(_t.stick)) return;
            _f.role = "stick";
            _f.twice = _t.tap_t <= TOUCH_TWICE_T;
            _t.stick = _d;
            return;
        }
        _f.role = touch_play_button(_f.x, _f.y);
        if (_f.role == "jump") _t.play.jump_pressed = true;
        else if (_f.role == "tongue") _t.play.tongue = true;
        else _t.play.parry = true;
        return;
    }
    if (_b != "") { _t.key = _b; return; }
    if (_t.mode == "tap") { _t.key = "ok"; return; }
    if (_t.mode == "keys")
    {
        _t.char = touch_char_at(_f.x, _f.y);
        if (_t.char != "") play_sfx(sfx.select);
        return;
    }
    for (var _i = 0; _i < array_length(_t.items); _i++)
    {
        var _it = _t.items[_i];
        if (!point_in_rectangle(_f.x, _f.y, _it.x1, _it.y1, _it.x2, _it.y2)) continue;
        repeat (abs(_it.i - _it.sel)) array_push(_t.queue, (_it.i > _it.sel) ? "down" : "up");
        if (_it.after != "") array_push(_t.queue, _it.after);
        return;
    }
}

/// Finger _f has just lifted.
function touch_lift(_f)
{
    var _t = global.touch;
    if (_f.role == "stick" || _f.role == "roll")
    {
        _t.stick = undefined;
        if (_f.role == "stick" && !_f.far && _f.t <= TOUCH_TAP_T) _t.tap_t = 0;
    }
    _f.role = "";
}

/// Reads the fingers, once a step (obj_game, at the top of its Step).
function touch_step()
{
    var _t = global.touch;
    if (!touch_device() && keyboard_check_pressed(vk_f9))
    {
        _t.on = !_t.on;
        play_sfx(sfx.select);
    }
    _t.key = "";
    _t.char = "";
    _t.play = touch_no_controls();
    if (_t.q_down) { keyboard_key_release(ord("Q")); _t.q_down = false; }
    if (!_t.on) { _t.queue = []; _t.items = []; return; }
    if (chat_open || note_open) { _t.items = []; return; }

    var _mode = touch_mode();
    // (A new screen: what the fingers were doing is over, until they lift.)
    if (_mode != _t.mode)
    {
        _t.mode = _mode;
        _t.queue = [];
        for (var _i = 0; _i < TOUCH_FINGERS; _i++) _t.fingers[_i].role = "none";
    }
    if (array_length(_t.queue) > 0) _t.key = array_shift(_t.queue);

    _t.tap_t++;
    _t.stick = undefined;
    for (var _i = 0; _i < TOUCH_FINGERS; _i++) if (_t.fingers[_i].down && (_t.fingers[_i].role == "stick" || _t.fingers[_i].role == "roll")) _t.stick = _i;
    for (var _i = 0; _i < TOUCH_FINGERS; _i++)
    {
        var _f = _t.fingers[_i], _now = touch_finger(_i), _was = _f.down;
        _f.down = _now.down;
        // (Quick thumbs can lift and land again in one step: that's a new tap too.)
        if (_was && (!_f.down || _now.land)) { touch_lift(_f); _was = false; }
        if (!_f.down) continue;
        _f.x = _now.x;
        _f.y = _now.y;
        if (!_was)
        {
            _f.x0 = _f.x;
            _f.y0 = _f.y;
            _f.t = 0;
            _f.far = false;
            _f.twice = false;
            _f.trail = [];
            touch_land(_f, _i);
        }
        else _f.t++;
        if (_mode == "play") touch_hold(_f);
    }
    _t.items = [];      // (the next frame draws them again)

    // Android's own Back button: back in the menus, and pause (or carry on) in a game.
    if (os_type == os_android && keyboard_check_pressed(vk_backspace))
        _t.key = (_mode == "play" || _mode == "paused") ? "pause" : "back";

    // The Hiss-mas Games look for the Q key itself to leave a paused game.
    if (_t.key == "quit" && state != "paused") { keyboard_key_press(ord("Q")); _t.q_down = true; }
}

/// What a finger that is down does in a game, every step (obj_game).
function touch_hold(_f)
{
    var _p = global.touch.play;
    var _dx = _f.x - _f.x0, _dy = _f.y - _f.y0;
    switch (_f.role)
    {
        case "stick":
        case "roll":
            if (point_distance(0, 0, _dx, _dy) > TOUCH_STICK_DEAD) _f.far = true;
            // (Tapped twice, and pushed sideways: a ball, until the thumb lifts.)
            if (_f.twice && _f.t <= 30 && abs(_dx) > TOUCH_STICK_DEAD * 1.3 && abs(_dx) >= abs(_dy)) _f.role = "roll";
            if (_f.role == "roll") _p.roll_held = true;
            // The stick's middle is where the thumb landed; it comes along if the thumb goes far.
            var _len = point_distance(0, 0, _dx, _dy);
            if (_len > TOUCH_STICK_R)
            {
                _f.x0 = _f.x - _dx * TOUCH_STICK_R / _len;
                _f.y0 = _f.y - _dy * TOUCH_STICK_R / _len;
                _dx = _f.x - _f.x0;
                _dy = _f.y - _f.y0;
            }
            _p.left  = _dx < -TOUCH_STICK_DEAD;
            _p.right = _dx > TOUCH_STICK_DEAD;
            if (_dy > TOUCH_STICK_DEAD * 1.5 && _dy > abs(_dx)) _p.down = true;
            break;

        case "jump":
            _p.jump_held = true;
            // A swipe from it: boost. (The jump has begun already, so it never waits: see hop_t in obj_player.)
            array_push(_f.trail, [_f.x, _f.y]);
            if (array_length(_f.trail) > TOUCH_SWIPE_T) array_shift(_f.trail);
            var _sx = _f.x - _f.trail[0][0], _sy = _f.y - _f.trail[0][1];
            if (touch_boost_up() ? (-_sy > TOUCH_SWIPE && -_sy > abs(_sx)) : (_sx > TOUCH_SWIPE && _sx > abs(_sy))) { _p.boost = true; _f.role = "boost"; }
            break;

        case "boost":
            // (Until it lifts. In the races the boost lasts as long.)
            _p.jump_held = true;
            if (touch_boost_down()) _p.down = true;
            break;

        case "tongue":
            _p.tongue_held = true;
            break;
    }
}

/// What to do on the screen for action _act, for the hints.
function touch_act_text(_act)
{
    switch (_act)
    {
        case "left":   return "stick left";
        case "right":  return "stick right";
        case "down":   return "stick down";
        case "roll":   return "double tap + push the stick";
        case "boost":  return touch_boost_up() ? "JUMP + swipe up" : "JUMP + swipe right";
    }
    return string_upper(_act) + " button";
}

/// A hint about keys, or what to say instead while the touch controls show.
function touch_hint(_keys, _touch = "") { return global.touch.on ? _touch : _keys; }

/// Draws the touch controls (the end of obj_game's Draw GUI, 640 x 360).
function touch_draw()
{
    var _t = global.touch;
    if (!_t.on || chat_open || note_open) return;
    var _mode = touch_mode();
    var _edge = make_colour_rgb(16, 26, 64);

    if (_mode == "play")
    {
        // The stick: where the thumb is, or faint where it can go.
        var _f = is_undefined(_t.stick) ? undefined : _t.fingers[_t.stick];
        var _held = !is_undefined(_f) && _f.down;
        var _sx = _held ? _f.x0 : 78, _sy = _held ? _f.y0 : 278;
        draw_set_alpha(_held ? 0.35 : 0.2);
        draw_set_colour(_edge);
        draw_circle(_sx, _sy, TOUCH_STICK_R, false);
        draw_set_alpha(_held ? 0.7 : 0.4);
        draw_set_colour(c_white);
        draw_circle(_sx, _sy, TOUCH_STICK_R, true);
        // (Gold while it rolls.)
        if (_held && _f.role == "roll") draw_set_colour(make_colour_rgb(255, 210, 60));
        draw_circle(_held ? _f.x : _sx, _held ? _f.y : _sy, 17, false);
    }

    if (_mode == "keys")
    {
        var _ks = touch_keys();
        draw_set_font(font_hud);
        for (var _i = 0; _i < array_length(_ks); _i++)
        {
            var _q = _ks[_i], _hit = false;
            for (var _k = 0; _k < TOUCH_FINGERS; _k++)
            {
                var _g = _t.fingers[_k];
                if (_g.down && abs(_g.x - _q.x) <= _q.w / 2 + 3 && abs(_g.y - _q.y) <= _q.h / 2 + 3) _hit = true;
            }
            draw_set_alpha(_hit ? 0.8 : 0.5);
            draw_set_colour(_hit ? make_colour_rgb(90, 120, 210) : _edge);
            draw_roundrect(_q.x - _q.w / 2, _q.y - _q.h / 2, _q.x + _q.w / 2, _q.y + _q.h / 2, false);
            draw_set_alpha(0.7);
            draw_set_colour(c_white);
            draw_roundrect(_q.x - _q.w / 2, _q.y - _q.h / 2, _q.x + _q.w / 2, _q.y + _q.h / 2, true);
            draw_set_alpha(1);
            hud_text(_q.x, _q.y - string_height("A") * 0.3, _q.ch, 0.6, fa_center);
        }
    }

    var _bs = touch_buttons(_mode);
    for (var _i = 0; _i < array_length(_bs); _i++)
    {
        var _b = _bs[_i], _on = false;
        for (var _k = 0; _k < TOUCH_FINGERS; _k++)
        {
            var _g = _t.fingers[_k];
            if (!_g.down) continue;
            if (_mode == "play" && _b.name != "pause") { if (_g.role == _b.name || (_g.role == "boost" && _b.name == "jump")) _on = true; }
            else if (point_distance(_g.x, _g.y, _b.x, _b.y) < _b.r + 8) _on = true;
        }
        draw_set_alpha(_on ? 0.65 : 0.35);
        draw_set_colour(_on ? make_colour_rgb(90, 120, 210) : _edge);
        draw_circle(_b.x, _b.y, _b.r, false);
        draw_set_alpha(0.7);
        draw_set_colour(c_white);
        draw_circle(_b.x, _b.y, _b.r, true);
        switch (_b.name)
        {
            case "left":  draw_triangle(_b.x - 9, _b.y, _b.x + 6, _b.y - 9, _b.x + 6, _b.y + 9, false); break;
            case "right": draw_triangle(_b.x + 9, _b.y, _b.x - 6, _b.y - 9, _b.x - 6, _b.y + 9, false); break;
            case "up":    draw_triangle(_b.x, _b.y - 9, _b.x - 9, _b.y + 6, _b.x + 9, _b.y + 6, false); break;
            case "down":  draw_triangle(_b.x, _b.y + 9, _b.x - 9, _b.y - 6, _b.x + 9, _b.y - 6, false); break;
            case "pause":
                if (_mode != "play") break;
                draw_rectangle(_b.x - 5, _b.y - 6, _b.x - 2, _b.y + 6, false);
                draw_rectangle(_b.x + 2, _b.y - 6, _b.x + 5, _b.y + 6, false);
                break;
        }
        draw_set_alpha(1);
        if (_b.text != "")
        {
            draw_set_font(font_hud);
            var _s = min(0.45, (_b.r * 1.6) / string_width(_b.text));
            hud_text(_b.x, _b.y - string_height("A") * _s / 2, _b.text, _s, fa_center, c_white, 0.9);
        }
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}
