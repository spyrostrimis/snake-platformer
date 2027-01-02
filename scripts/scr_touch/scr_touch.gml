/// Touch controls, for phones and tablets: a stick under the left thumb, buttons under the right one,
/// and menus that can be tapped. In a game the whole right half of the screen is buttons: a tap there
/// presses the nearest one. Boost: JUMP, and swipe from it (up for Peto's rocket, right for the rest);
/// roll: double tap the stick. They show on Android and iOS, and in
/// the browser version on phones and tablets; on a computer F9 switches
/// them on and off to try them with the mouse (which is one finger).
/// Which buttons there are, and what they are called, depends on the game: see touch_looks(). Their size and
/// places, and which hand has the stick, are in Options > Touch controls.
///
/// The rest of the game hardly knows: read_controls() adds touch_play() to a player's controls, and
/// the menus ask touch_key("ok"), touch_key("back")... next to their keys. touch_step() runs once a
/// step, at the top of obj_game's Step; touch_draw() at the end of its Draw GUI.
/// Everything here is in the HUD's 640 x 360. (The black bars at the sides of a wide phone are
/// outside it, below 0 and over 640, and count too.)

#macro TOUCH_FINGERS 5
#macro TOUCH_STICK_R 44         // the stick's ring...
#macro TOUCH_STICK_PULL 26      // ... and how far its knob goes from the middle (short, so that the snake turns round quickly)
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
        mode: "menu",           // play | paused | menu | keys (a code to type) | tap (a tap anywhere goes on) | move (the buttons, in Options)
        key: "",                // the menu key tapped this step: ok, back, up, down, left, right, pause, quit, skip, reset
        queue: [],              // the keys still to come, one a step (a tap on a list walks to its item)
        items: [],              // the tappable items the last frame drew (touch_item)
        fingers: [],
        stick: undefined,       // the finger on the stick
        tap_t: 1000,            // steps since the stick was last tapped (for a double tap)
        ball: false,            // rolled up with two quick taps: it stays a ball until the stick is next let go
        play: touch_no_controls(),
        char: "",               // the letter tapped this step, on the keys of a room code or an IP
        typed: "",              // keyboard_string as the game left it (see touch_text)
    };
    for (var _i = 0; _i < TOUCH_FINGERS; _i++) array_push(global.touch.fingers, { down: false, x: 0, y: 0, x0: 0, y0: 0, t: 0, role: "", far: false, twice: false, trail: [], grab_x: 0, grab_y: 0 });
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
    // ("up" is only for the hockey match: see xmas_hockey_controls.)
    return { left: false, right: false, up: false, down: false, jump_pressed: false, jump_held: false, tongue: false, tongue_held: false, roll_held: false, boost: false, parry: false };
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
        case "title":  return (menu_page == "touch_move") ? "move" : "menu";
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

/// The game on the screen now, or the one of the card chosen on the Hiss-mas Games' page (for its hints).
function touch_game()
{
    static _cards = ["race", "word", "snow", "gods", "skate"];      // (in the order of xmas_events)
    with (obj_game)
    {
        switch (state)
        {
            case "xrace":  return "race";
            case "xword":  return "word";
            case "xsnow":  return "snow";
            case "xgods":  return "gods";
            case "xskate": return (is_struct(xmas.skate) && xmas.skate.rules.hockey) ? "hockey" : "skate";
            case "title":  if (menu_page == "xmas_games" && xmas.event < array_length(_cards)) return _cards[xmas.event]; break;
            case "online": if (xmas.room_page == "xmas_games" && xmas.event < array_length(_cards)) return _cards[xmas.event]; break;
        }
    }
    return "main";
}

/// The buttons game _game uses, with what they say and their picture (touch_icon).
function touch_looks(_game)
{
    static _jump = ["JUMP", "jump"], _tongue = ["TONGUE", "tongue"], _parry = ["PARRY", "parry"];
    switch (_game)
    {
        case "race":   return { jump: _jump, tongue: ["PRESENT", "present"], parry: ["SNOW", "snow"] };
        case "word":   return { jump: _jump, tongue: _tongue };
        case "snow":   return { jump: _jump, tongue: ["SNOWBALL", "ball"], parry: _parry };
        case "skate":  return { jump: _jump, tongue: ["GRAB", "tongue"] };
        case "hockey": return { jump: ["DASH", "dash"], tongue: ["SHOOT", "shoot"] };
    }
    return { jump: _jump, tongue: _tongue, parry: _parry };
}

/// Where button _name is if it was never moved, and its size: [x, y, r] (for the right hand).
function touch_base(_name)
{
    switch (_name)
    {
        // (There has to be room right of JUMP for the boost's swipe. A wide phone has its black bar there, a tablet doesn't.)
        case "jump":   return [578 - clamp(18 - touch_bar(), 0, 18), 284, 42];
        case "tongue": return [468, 314, 32];
    }
    return [590, 196, 24];
}

/// How wide the black bar at each side of the screen is, in the HUD's units (0 on a tablet).
function touch_bar()
{
    return max(0, (window_get_width() / max(1, window_get_height()) * 360 - 640) / 2);
}

/// True if the stick is at the right and the buttons at the left.
function touch_left_handed() { return obj_game.settings.touch_left; }

/// The buttons of a game, as the player has set them in Options: { name, x, y, r, text, icon }.
function touch_play_buttons()
{
    var _look = touch_looks(touch_game()), _s = obj_game.settings, _bs = [];
    static _names = ["jump", "tongue", "parry"];
    for (var _i = 0; _i < 3; _i++)
    {
        var _n = _names[_i], _l = _look[$ _n];
        if (is_undefined(_l)) continue;
        var _b = touch_base(_n), _by = _s.touch_move[$ _n], _r = _b[2] * _s.touch_size / 100;
        var _at = touch_fit(_b[0] + _by[0], _b[1] + _by[1], _r);
        array_push(_bs, { name: _n, x: _s.touch_left ? 640 - _at[0] : _at[0], y: _at[1], r: _r, text: _l[0], icon: _l[1] });
    }
    return _bs;
}

/// (_x, _y), or the nearest place to it where a button as big as _r fits (for the right hand).
function touch_fit(_x, _y, _r)
{
    return [clamp(_x, 304 + _r, 638 + touch_bar() - _r), clamp(_y, 92 + _r, 358 - _r)];
}

/// The round buttons of mode _mode: { name, x, y, r, text }. (Those of a game have an icon too.)
function touch_buttons(_mode)
{
    switch (_mode)
    {
        case "play":
            var _play = touch_play_buttons();
            array_push(_play, { name: "pause", x: 320, y: 56, r: 14, text: "" });
            return _play;
        case "move":
            return [{ name: "ok", x: 292, y: 82, r: 22, text: "DONE" }, { name: "reset", x: 348, y: 82, r: 22, text: "RESET" }];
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

/// True where a double tap on the stick makes a ball: in the levels (obj_game).
function touch_rolls() { return state == "play"; }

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
        if (_b == "" && (touch_left_handed() ? 640 - _f.x : _f.x) < 300)
        {
            if (!is_undefined(_t.stick)) return;
            // (Tapped twice: a ball, until the thumb lifts.)
            _f.twice = touch_rolls() && _t.tap_t <= TOUCH_TWICE_T;
            if (_f.twice) _t.tap_t = 1000;
            _f.role = (_f.twice || _t.ball) ? "roll" : "stick";
            _t.stick = _d;
            return;
        }
        _f.role = (_b != "") ? _b : touch_play_button(_f.x, _f.y);
        if (_f.role == "jump") _t.play.jump_pressed = true;
        else if (_f.role == "tongue") _t.play.tongue = true;
        else _t.play.parry = true;
        return;
    }
    if (_b != "") { _t.key = _b; return; }
    if (_t.mode == "move")
    {
        // A button to drag.
        var _bs = touch_play_buttons(), _n = touch_button_at("play", _f.x, _f.y);
        for (var _i = 0; _i < array_length(_bs); _i++)
        {
            if (_bs[_i].name != _n) continue;
            _f.role = _n;
            _f.grab_x = _bs[_i].x - _f.x;
            _f.grab_y = _bs[_i].y - _f.y;
        }
        return;
    }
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
        var _tap = !_f.far && _f.t <= TOUCH_TAP_T;
        if (_f.role == "stick" && _tap) _t.tap_t = 0;
        // (Two quick taps, and the thumb's gone again: it stays a ball, until the stick is next let go.)
        _t.ball = _f.role == "roll" && _f.twice && _tap;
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
    if (!_t.on) { _t.queue = []; _t.items = []; return; }
    if (chat_open || note_open) { _t.items = []; return; }

    var _mode = touch_mode();
    // (A new screen: what the fingers were doing is over, until they lift.)
    if (_mode != _t.mode)
    {
        _t.mode = _mode;
        _t.queue = [];
        _t.ball = false;
        _t.tap_t = 1000;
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
        else if (_mode == "move") touch_drag(_f);
    }
    if (_t.ball) _t.play.roll_held = true;
    _t.items = [];      // (the next frame draws them again)

    // Android's own Back button: back in the menus, and pause (or carry on) in a game.
    if (os_type == os_android && keyboard_check_pressed(vk_backspace))
        _t.key = (_mode == "play" || _mode == "paused") ? "pause" : "back";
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
            if (_f.role == "roll") _p.roll_held = true;
            // The stick's middle is where the thumb landed; it comes along if the thumb goes far.
            var _len = point_distance(0, 0, _dx, _dy);
            if (_len > TOUCH_STICK_PULL)
            {
                _f.x0 = _f.x - _dx * TOUCH_STICK_PULL / _len;
                _f.y0 = _f.y - _dy * TOUCH_STICK_PULL / _len;
                _dx = _f.x - _f.x0;
                _dy = _f.y - _f.y0;
            }
            if (touch_game() == "hockey")
            {
                // Every way: up, down, and between them.
                if (_len <= TOUCH_STICK_DEAD) break;
                _p.left  = _dx < -_len * 0.38;
                _p.right = _dx > _len * 0.38;
                _p.up    = _dy < -_len * 0.38;
                _p.down  = _dy > _len * 0.38;
                break;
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

/// In Options: button _f.role goes along with finger _f, round the other buttons (obj_game).
function touch_drag(_f)
{
    var _by = settings.touch_move[$ _f.role];
    if (is_undefined(_by)) return;
    var _bs = touch_play_buttons(), _x = _f.x + _f.grab_x, _y = _f.y + _f.grab_y, _r = 0;
    for (var _i = 0; _i < array_length(_bs); _i++) if (_bs[_i].name == _f.role) _r = _bs[_i].r;
    for (var _i = 0; _i < array_length(_bs); _i++)
    {
        var _b = _bs[_i], _gap = _b.r + _r + 4, _d = point_distance(_b.x, _b.y, _x, _y);
        if (_b.name == _f.role || _d >= _gap) continue;
        var _way = (_d < 1) ? 90 : point_direction(_b.x, _b.y, _x, _y);
        _x = _b.x + lengthdir_x(_gap, _way);
        _y = _b.y + lengthdir_y(_gap, _way);
    }
    var _at = touch_fit(settings.touch_left ? 640 - _x : _x, _y, _r), _base = touch_base(_f.role);
    _x = settings.touch_left ? 640 - _at[0] : _at[0];
    // (No room there: it stays where it was.)
    for (var _i = 0; _i < array_length(_bs); _i++) if (_bs[_i].name != _f.role && point_distance(_bs[_i].x, _bs[_i].y, _x, _at[1]) < _bs[_i].r + _r) return;
    _by[0] = _at[0] - _base[0];
    _by[1] = _at[1] - _base[1];
}

/// The buttons back where they were at first.
function touch_move_defaults() { return { jump: [0, 0], tongue: [0, 0], parry: [0, 0] }; }

/// What to do on the screen for action _act, for the hints.
function touch_act_text(_act)
{
    switch (_act)
    {
        case "left":   return "stick left";
        case "right":  return "stick right";
        case "down":   return "stick down";
        case "roll":   return "double tap the stick";
        case "boost":  return touch_boost_up() ? "JUMP + swipe up" : "JUMP + swipe right";
    }
    var _look = touch_looks(touch_game())[$ _act];
    return (is_undefined(_look) ? string_upper(_act) : _look[0]) + " button";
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

    var _see = settings.touch_see / 50;
    if (_mode == "play" || _mode == "move")
    {
        // The stick: where the thumb is, or faint where it can go.
        var _f = is_undefined(_t.stick) ? undefined : _t.fingers[_t.stick];
        var _held = !is_undefined(_f) && _f.down;
        var _sx = _held ? _f.x0 : (touch_left_handed() ? 562 : 78), _sy = _held ? _f.y0 : 278;
        draw_set_alpha(min(0.9, (_held ? 0.35 : 0.2) * _see));
        draw_set_colour(_edge);
        draw_circle(_sx, _sy, TOUCH_STICK_R, false);
        draw_set_alpha(min(1, (_held ? 0.7 : 0.4) * _see));
        draw_set_colour(c_white);
        draw_circle(_sx, _sy, TOUCH_STICK_R, true);
        // (Gold while it rolls.)
        if (_t.ball || (_held && _f.role == "roll")) draw_set_colour(make_colour_rgb(255, 210, 60));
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
    if (_mode == "move") _bs = array_concat(touch_play_buttons(), _bs);
    for (var _i = 0; _i < array_length(_bs); _i++)
    {
        var _b = _bs[_i], _on = false;
        for (var _k = 0; _k < TOUCH_FINGERS; _k++)
        {
            var _g = _t.fingers[_k];
            if (!_g.down) continue;
            if (!is_undefined(_b[$ "icon"])) { if (_g.role == _b.name || (_g.role == "boost" && _b.name == "jump")) _on = true; }
            else if (point_distance(_g.x, _g.y, _b.x, _b.y) < _b.r + 8) _on = true;
        }
        touch_draw_button(_b, _on, (_mode == "play" || !is_undefined(_b[$ "icon"])) ? _see : 1, _mode);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}

/// One round button (touch_buttons), _on while a finger is on it; _see: how well it's seen (1: as usual).
function touch_draw_button(_b, _on, _see = 1, _mode = "play")
{
    draw_set_alpha(min(0.9, (_on ? 0.65 : 0.35) * _see));
    draw_set_colour(_on ? make_colour_rgb(90, 120, 210) : make_colour_rgb(16, 26, 64));
    draw_circle(_b.x, _b.y, _b.r, false);
    draw_set_alpha(min(1, 0.7 * _see));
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
    if (_b.text == "") return;
    draw_set_font(obj_game.font_hud);
    var _icon = _b[$ "icon"], _high = string_height("A");
    if (is_undefined(_icon))
    {
        var _s = min(0.45, (_b.r * 1.6) / string_width(_b.text));
        hud_text(_b.x, _b.y - _high * _s / 2, _b.text, _s, fa_center, c_white, 0.9);
        return;
    }
    // A game's button: its picture, and its name below.
    var _seen = min(1, 0.9 * _see), _s = min(0.011 * _b.r, (_b.r * 1.45) / string_width(_b.text));
    touch_icon(_icon, _b.x, _b.y - _b.r * 0.2, _b.r / 30, _seen);
    hud_text(_b.x, _b.y + _b.r * 0.45 - _high * _s / 2, _b.text, _s, fa_center, c_white, _seen);
}

/// The picture _icon of a game's button, about 26 _s wide, with its middle at (_x, _y).
function touch_icon(_icon, _x, _y, _s, _alpha, _dark = false)
{
    // (First its shadow, so that it can be seen on ice and snow too.)
    if (!_dark) touch_icon(_icon, _x + 1.2, _y + 1.4, _s, _alpha * 0.75, true);
    draw_set_alpha(_alpha);
    draw_set_colour(_dark ? make_colour_rgb(10, 16, 44) : c_white);
    switch (_icon)
    {
        case "jump":
            draw_triangle(_x, _y - 13 * _s, _x - 12 * _s, _y, _x + 12 * _s, _y, false);
            draw_rectangle(_x - 4.5 * _s, _y, _x + 4.5 * _s, _y + 9 * _s, false);
            break;
        case "tongue":
            // (A wavy one, forked at its tip.)
            if (!_dark) draw_set_colour(make_colour_rgb(255, 120, 145));
            for (var _q = 0; _q <= 1; _q += 0.05) draw_circle(_x + (-12 + 17 * _q) * _s, _y + (2 - 4 * sin(_q * 5)) * _s, (3.6 - _q) * _s, false);
            draw_line_width(_x + 5 * _s, _y + 6 * _s, _x + 11 * _s, _y + 0.5 * _s, 2.8 * _s);
            draw_line_width(_x + 5 * _s, _y + 6 * _s, _x + 13 * _s, _y + 7.5 * _s, 2.8 * _s);
            break;
        case "parry":
            draw_rectangle(_x - 10 * _s, _y - 10 * _s, _x + 10 * _s, _y + 1 * _s, false);
            draw_triangle(_x - 10 * _s, _y + 1 * _s, _x + 10 * _s, _y + 1 * _s, _x, _y + 12 * _s, false);
            break;
        case "present":
            draw_rectangle(_x - 10 * _s, _y - 3 * _s, _x + 10 * _s, _y + 10 * _s, false);
            draw_triangle(_x, _y - 4 * _s, _x - 9 * _s, _y - 11 * _s, _x - 9 * _s, _y - 3 * _s, false);
            draw_triangle(_x, _y - 4 * _s, _x + 9 * _s, _y - 11 * _s, _x + 9 * _s, _y - 3 * _s, false);
            if (!_dark) draw_set_colour(make_colour_rgb(230, 60, 70));
            draw_rectangle(_x - 2 * _s, _y - 3 * _s, _x + 2 * _s, _y + 10 * _s, false);
            break;
        case "snow":
            for (var _a = 0; _a < 180; _a += 60) draw_line_width(_x - lengthdir_x(12 * _s, _a + 30), _y - lengthdir_y(12 * _s, _a + 30), _x + lengthdir_x(12 * _s, _a + 30), _y + lengthdir_y(12 * _s, _a + 30), 3 * _s);
            break;
        case "ball":
            draw_circle(_x + 4 * _s, _y, 8 * _s, false);
            for (var _k = -1; _k <= 1; _k++) draw_line_width(_x - 14 * _s, _y + _k * 5 * _s, _x - 7 * _s, _y + _k * 5 * _s, 2 * _s);
            break;
        case "dash":
            for (var _k = -1; _k <= 1; _k++)
            {
                draw_line_width(_x + (_k * 8 - 4) * _s, _y - 9 * _s, _x + (_k * 8 + 4) * _s, _y, 3.5 * _s);
                draw_line_width(_x + (_k * 8 + 4) * _s, _y, _x + (_k * 8 - 4) * _s, _y + 9 * _s, 3.5 * _s);
            }
            break;
        case "shoot":
            draw_line_width(_x - 12 * _s, _y - 12 * _s, _x - 3 * _s, _y + 7 * _s, 4 * _s);
            draw_line_width(_x - 4.5 * _s, _y + 7 * _s, _x + 5 * _s, _y + 7 * _s, 5 * _s);
            draw_ellipse(_x + 7 * _s, _y + 3.5 * _s, _x + 16 * _s, _y + 9.5 * _s, false);
            break;
    }
    draw_set_colour(c_white);
    draw_set_alpha(1);
}
