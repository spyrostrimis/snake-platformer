/// HOW TO PLAY: the pages a Hiss-mas Game shows before it starts, once it was chosen on its card. Each page has the
/// game itself playing in a window, over and over, with a few words under it and the keys at its sides, which light
/// up as they are pressed in the window. Enter goes on, but only HOWTO_WAIT steps after a page has come, so nobody
/// gets through it by hammering Enter. Esc skips them all and starts the game. A rematch doesn't show them again.
///
/// To give a game these pages (see scr_xmas_snow_demo, the snowball duel's, scr_xmas_race_demo, the race's,
/// scr_xmas_gods_demo, the temple heist's, scr_xmas_skate_demo, the skating's, and scr_xmas_word_demo, the word
/// contest's, which come before each of their levels):
///  - its start function puts a HissHowTo in its howto, when it was started from its card;
///  - its draw function starts with if (xmas_howto_draw(_ev)) return;
///  - online, its step starts with if (xmas_howto_net_step(_ev, _menu)) return; (on one PC xmas_event_step does it),
///    and its start event says whether there are pages.
/// Phones and tablets don't show them. Online such a player is through at once, and waits for a friend who has them.
#macro HOWTO_WAIT 150           // steps a page stays before Enter works (2.5 seconds)
#macro HOWTO_SKIP 60            // ... and steps the first page stays before Esc does (1 second)
#macro HOWTO_X 128              // the window with the game (640 x 360)
#macro HOWTO_Y 46
#macro HOWTO_W 384
#macro HOWTO_H 216

/// _name: the game's. _pages: [{ title, text: [lines], keys: [{ acts: [the keys], label: [lines] }] }]. A pair of keys, left and
/// right, can have an each: a word for the one away from the middle of the screen, and one for the one towards it.
/// _demo(_page): makes the game that plays on a page: a struct with step(), draw_demo() (which fills HOWTO_W x HOWTO_H),
/// and done (then it's made again), hint (a word in the window), quiet (no sounds), teacher (the player it shows),
/// mirrored (the other player stands on the other side, so what is left for one is right for the other), lit (steps each key
/// on its pages still glows: left, right, down, jump, tongue, parry) and vain (a key that does nothing now, or "").
function HissHowTo(_name, _pages, _demo) constructor
{
    name = _name;
    pages = _pages;
    make = _demo;
    at = 0;
    t = 0;                      // steps on this page
    loop_t = 0;                 // steps since its game began (again)
    early_t = 0;                // steps left of "not so fast"
    passed = false;             // online: this player is through
    friend_passed = false;      // ... and so is the friend
    surf = -1;
    demo = make(0);

    /// One step. True once the last page has been left.
    static step = function(_menu)
    {
        t++;
        loop_t++;
        if (early_t > 0) early_t--;
        demo.step();
        if (demo.done)
        {
            // (Its sounds only once.)
            demo = make(at);
            demo.quiet = true;
            loop_t = 0;
        }
        if (passed) return false;
        if (_menu.back)
        {
            // (Only the first page waits a moment for that.)
            if (at == 0 && t < HOWTO_SKIP) { early_t = 45; return false; }
            obj_game.play_sfx(obj_game.sfx.select);
            passed = true;
            t = 0;
            return true;
        }
        if (!_menu.ok) return false;
        if (t < HOWTO_WAIT) { early_t = 45; return false; }
        obj_game.play_sfx(obj_game.sfx.select);
        if (at == array_length(pages) - 1) { passed = true; t = 0; return true; }
        at++;
        t = 0;
        loop_t = 0;
        early_t = 0;
        demo = make(at);
        return false;
    };

    /// Its picture isn't needed any more.
    static free = function() { if (surface_exists(surf)) surface_free(surf); };

    /// Draws the page over the whole screen (640 x 360).
    static draw = function()
    {
        var _pg = pages[at], _n = array_length(pages), _hint = make_colour_rgb(190, 210, 255), _gold = make_colour_rgb(255, 230, 120);
        var _c1 = make_colour_rgb(14, 12, 44), _c2 = make_colour_rgb(44, 40, 104);
        draw_rectangle_colour(0, 0, 640, 360, _c1, _c1, _c2, _c2, false);
        for (var _i = 0; _i < 4; _i++) xmas_lights(_i * 160, 4, _i * 160 + 160, 4, 10, 9);
        hud_text(63, 28, "HOW TO PLAY", 0.3, fa_center, _hint);
        hud_text(577, 28, string(at + 1) + " / " + string(_n), 0.3, fa_center, _hint);
        xmas_rainbow_text(320, 18, _pg.title, 0.62);

        draw_window();
        var _online = obj_game.net_mode != "";
        for (var _i = 0; _i < 2; _i++) if (_online ? _i == obj_game.my_pid : (_i == 0 || !xmas_cpu_on())) draw_keys(_i, _pg.keys);
        if (xmas_cpu_on()) xmas_cpu_draw_side();

        for (var _i = 0; _i < array_length(_pg.text); _i++) body_text(320, HOWTO_Y + HOWTO_H + 6 + _i * 15, _pg.text[_i], c_white, fa_center);

        // What Enter does, or how long until it does.
        if (passed) body_text(320, 322, "Waiting for your friend to finish reading...", make_colour_rgb(160, 255, 140), fa_center);
        else if (t < HOWTO_WAIT)
        {
            draw_set_colour(make_colour_rgb(10, 8, 30));
            draw_roundrect_ext(218, 318, 422, 334, 8, 8, false);
            draw_set_colour((early_t > 0) ? make_colour_rgb(200, 90, 60) : make_colour_rgb(70, 92, 170));
            draw_roundrect_ext(220, 320, 220 + max(8, 200 * t / HOWTO_WAIT), 332, 6, 6, false);
            draw_set_colour(c_white);
            hud_text(320 + ((early_t > 0) ? sin(early_t * 1.6) * 3 : 0), 320, (early_t > 0) ? "NOT SO FAST! WATCH FIRST" : "WATCH FIRST...", 0.28, fa_center);
        }
        else if ((obj_game.frame div 25) mod 3 != 0) hud_text(320, 316, xmas_hint_key("ENTER", "A") + ((at == _n - 1) ? ": PLAY!" : ": NEXT"), 0.5, fa_center, _gold);
        if (_online && friend_passed && !passed) body_text(320, 303, "Your friend is ready.", make_colour_rgb(160, 255, 140), fa_center);
        body_text(320, 342, xmas_hint_key("Esc", "B") + (!passed ? ": skip this and play" : ": back to " + ((_online && obj_game.xmas.room_page == "") ? "the room" : "the Hiss-mas Games")), _hint, fa_center);
    };

    /// The window with the game in it, on a surface so nothing sticks out.
    static draw_window = function()
    {
        var _m = matrix_get(matrix_world);
        if (!surface_exists(surf)) surf = surface_create(HOWTO_W * 2, HOWTO_H * 2);
        surface_set_target(surf);
        matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 2, 2, 1));
        demo.draw_demo();
        if (demo.hint != "") fit_text(HOWTO_W / 2, 12, demo.hint, 0.5, 330, make_colour_rgb(255, 230, 120));
        // (It comes out of the dark, each time it begins.)
        if (loop_t < 16)
        {
            draw_set_colour(c_black);
            draw_set_alpha(1 - loop_t / 16);
            draw_rectangle(-1, -1, HOWTO_W + 1, HOWTO_H + 1, false);
            draw_set_alpha(1);
            draw_set_colour(c_white);
        }
        surface_reset_target();
        matrix_set(matrix_world, _m);
        draw_set_colour(make_colour_rgb(255, 216, 90));
        draw_roundrect_ext(HOWTO_X - 3, HOWTO_Y - 3, HOWTO_X + HOWTO_W + 3, HOWTO_Y + HOWTO_H + 3, 8, 8, false);
        draw_set_colour(c_white);
        gpu_set_blendenable(false);
        draw_surface_ext(surf, HOWTO_X, HOWTO_Y, 0.5, 0.5, 0, c_white, 1);
        gpu_set_blendenable(true);
    };

    /// Player _pid's keys for this page, at its side of the window.
    static draw_keys = function(_pid, _keys)
    {
        var _g = obj_game, _online = _g.net_mode != "", _ks = (_online || _pid == 0) ? "p1" : "p2";
        var _first = xmas_first_snake(), _sn = _g.xmas.snakes[(_pid == 0) ? _first : 1 - _first];
        var _x = (_pid == 0) ? 63 : 577, _y = 84;
        hud_text(_x, 50, _online ? "YOU" : "P" + string(_pid + 1), 0.4, fa_center, _sn.colour);
        hud_text(_x, 64, _sn.name, 0.32, fa_center, _sn.colour);
        if (shows_pad(_pid)) { draw_pad(_pid, _ks, _x, _keys); return; }
        for (var _i = 0; _i < array_length(_keys); _i++)
        {
            var _k = _keys[_i], _n = array_length(_k.acts), _w = (_n > 1) ? 50 : 84, _each = variable_struct_exists(_k, "each");
            for (var _j = 0; _j < _n; _j++)
            {
                var _act = _k.acts[_j];
                draw_key(_x + (_j - (_n - 1) / 2) * 56, _y, _w, xmas_first_key(_ks, _act), glows(_pid, _act), demo.vain == _act);
                if (_each) fit_text(_x + (_j - (_n - 1) / 2) * 56, _y + 27, _k.each[(_act == "right") == (_pid == 0)], 0.27, 52, make_colour_rgb(255, 230, 120));
            }
            if (_each) _y += 12;
            for (var _j = 0; _j < array_length(_k.label); _j++) fit_text(_x, _y + 27 + _j * 11, _k.label[_j], 0.27, 118, c_white);
            _y += 34 + array_length(_k.label) * 11;
        }
    };

    /// True if player _pid's side shows a controller: it plays with one, or both play with the keyboard, and it's
    /// Sockee's (one side with keys is enough, so the pages show both ways to play).
    static shows_pad = function(_pid)
    {
        var _online = obj_game.net_mode != "";
        if (set_uses_pad((_online || _pid == 0) ? "p1" : "p2")) return true;
        var _first = xmas_first_snake();
        return !_online && !xmas_cpu_on() && ((_pid == 0) ? _first : 1 - _first) == 1 && !set_uses_pad((_pid == 0) ? "p2" : "p1");
    };

    /// The controller of player _pid (key set _ks), with the buttons for this page lit, and under it what they do.
    static draw_pad = function(_pid, _ks, _x, _keys)
    {
        // Where the buttons are on spr_xmas_pad, and in which of its pictures: [left, top, width, height, picture].
        static _at = {};
        if (variable_struct_names_count(_at) == 0)
        {
            var _put = function(_to, _b, _where) { _to[$ string(_b)] = _where; };
            _put(_at, gp_face1, [162, 74, 28, 28, 1]);
            _put(_at, gp_face4, [162, 40, 28, 28, 1]);
            _put(_at, gp_face3, [145, 57, 28, 28, 3]);
            _put(_at, gp_face2, [179, 57, 28, 28, 3]);
            _put(_at, gp_shoulderlb, [24, 0, 52, 17, 1]);
            _put(_at, gp_shoulderrb, [160, 0, 52, 17, 1]);
            _put(_at, gp_shoulderl, [20, 16, 64, 28, 3]);
            _put(_at, gp_shoulderr, [152, 16, 64, 28, 3]);
            _put(_at, gp_padl, [68, 98, 15, 16, 1]);
            _put(_at, gp_padr, [93, 98, 15, 16, 1]);
            _put(_at, gp_padu, [80, 86, 16, 15, 1]);
            _put(_at, gp_padd, [80, 111, 16, 15, 1]);
        }
        var _px = _x - 59, _py = 80, _lean = 0, _y = 174;
        draw_sprite_ext(spr_xmas_pad, 0, _px, _py, 0.5, 0.5, 0, c_white, 1);
        for (var _i = 0; _i < array_length(_keys); _i++)
        {
            var _k = _keys[_i], _each = variable_struct_exists(_k, "each");
            if (array_length(_k.acts) > 1)
            {
                // Left and right: the stick.
                var _l = glows(_pid, "left"), _r = glows(_pid, "right");
                _lean = _r - _l;
                draw_stick(_x, _y + 10, _l, _r);
                if (_each) for (var _j = 0; _j < 2; _j++) fit_text(_x + (_j * 2 - 1) * 40, _y + 3, _k.each[_j == (_pid == 0)], 0.27, 40, make_colour_rgb(255, 230, 120));
            }
            else
            {
                var _act = _k.acts[0], _list = obj_game.settings.pads[$ _ks][$ _act], _b = -1, _on = glows(_pid, _act), _vain = demo.vain == _act;
                for (var _j = array_length(_list) - 1; _j >= 0; _j--) if (_list[_j] >= 0) _b = _list[_j];
                var _w = _at[$ string(_b)];
                if (!is_undefined(_w))
                {
                    draw_sprite_part_ext(spr_xmas_pad, _w[4] + _on, _w[0], _w[1], _w[2], _w[3], _px + _w[0] / 2, _py + _w[1] / 2, 0.5, 0.5, c_white, 1);
                    if (_on && _vain) draw_cross(_px + (_w[0] + _w[2] / 2) / 2, _py + (_w[1] + _w[3] / 2) / 2, 8);
                }
                draw_pad_button(_x, _y + 10, _b, _on, _vain);
            }
            for (var _j = 0; _j < array_length(_k.label); _j++) fit_text(_x, _y + 23 + _j * 11, _k.label[_j], 0.27, 118, c_white);
            _y += 29 + array_length(_k.label) * 11;
        }
        // The left stick's cap leans the way it's pushed.
        draw_sprite_part_ext(spr_xmas_pad, (_lean != 0) ? 4 : 3, 45, 54, 34, 34, _px + 22.5 + _lean * 4, _py + 27, 0.5, 0.5, c_white, 1);
    };

    /// True while player _pid's button for _act is pressed in the window. (Where the other player stands on the other
    /// side, its left is the way the one in the window goes right.)
    static glows = function(_pid, _act)
    {
        if (demo.mirrored && _pid != demo.teacher) { if (_act == "left") _act = "right"; else if (_act == "right") _act = "left"; }
        return demo.lit[$ _act] > 0;
    };

    /// Button _b of a controller, by itself: round if it's one of the four, in its colour.
    static draw_pad_button = function(_x, _y, _b, _on, _vain)
    {
        var _col = make_colour_rgb(255, 154, 60), _name = pad_name(_b), _w = (string_length(_name) > 2) ? 26 : 15, _round = true;
        switch (_b)
        {
            case gp_face1: _col = make_colour_rgb(70, 192, 74); break;
            case gp_face2: _col = make_colour_rgb(238, 64, 72); break;
            case gp_face3: _col = make_colour_rgb(60, 140, 240); break;
            case gp_face4: _col = make_colour_rgb(255, 200, 40); break;
            default: _round = false;
        }
        var _ink = make_colour_rgb(42, 26, 48), _gold = make_colour_rgb(255, 210, 60);
        for (var _i = 0; _i < 3; _i++)
        {
            // Its edge, the ring that glows when it's pressed, and the button.
            if (_i == 1 && !_on) continue;
            draw_set_colour([_ink, _gold, _col][_i]);
            var _d = [_on ? 2.6 : 1.4, 1.8, 0][_i];
            if (_round) draw_circle(_x, _y, 8.6 + _d, false);
            else draw_roundrect_ext(_x - _w - _d, _y - 8 - _d, _x + _w + _d, _y + 8 + _d, 10, 10, false);
        }
        draw_set_colour(c_white);
        fit_text(_x, _y - 8, _name, 0.38, _w * 2 - 6, c_white);
        if (_on && _vain) draw_cross(_x, _y, 11);
    };

    /// The stick by itself, with an arrow on each side; _l, _r: it's pushed that way.
    static draw_stick = function(_x, _y, _l, _r)
    {
        var _ink = make_colour_rgb(42, 26, 48), _gold = make_colour_rgb(255, 210, 60), _on = _l || _r;
        draw_set_colour(_ink);
        draw_circle(_x, _y, 10, false);
        draw_set_colour(make_colour_rgb(170, 182, 226));
        draw_circle(_x, _y, 8.8, false);
        draw_set_colour(_ink);
        draw_circle(_x + (_r - _l) * 3, _y, 7.4, false);
        draw_set_colour(_on ? _gold : make_colour_rgb(98, 110, 168));
        draw_circle(_x + (_r - _l) * 3, _y, 6, false);
        draw_set_colour(_l ? _gold : c_white);
        draw_triangle(_x - 18, _y, _x - 12.5, _y - 5, _x - 12.5, _y + 5, false);
        draw_set_colour(_r ? _gold : c_white);
        draw_triangle(_x + 18, _y, _x + 12.5, _y - 5, _x + 12.5, _y + 5, false);
        draw_set_colour(c_white);
    };

    /// A red cross: this does nothing now.
    static draw_cross = function(_x, _y, _r)
    {
        draw_set_colour(make_colour_rgb(255, 40, 50));
        draw_line_width(_x - _r, _y - _r, _x + _r, _y + _r, _r * 0.36);
        draw_line_width(_x - _r, _y + _r, _x + _r, _y - _r, _r * 0.36);
        draw_set_colour(c_white);
    };

    /// A key with _text on it; _on: it's pressed; _vain: that does nothing.
    static draw_key = function(_x, _y, _w, _text, _on, _vain)
    {
        var _d = _on ? 3 : 0;
        draw_set_colour(make_colour_rgb(8, 6, 26));
        draw_roundrect_ext(_x - _w / 2 - 1, _y - 1 + _d, _x + _w / 2 + 1, _y + 24, 8, 8, false);
        draw_set_colour(_on ? (_vain ? make_colour_rgb(120, 24, 34) : make_colour_rgb(190, 130, 30)) : make_colour_rgb(120, 128, 170));
        draw_roundrect_ext(_x - _w / 2, _y + _d, _x + _w / 2, _y + 23, 8, 8, false);
        draw_set_colour(_on ? (_vain ? make_colour_rgb(236, 84, 84) : make_colour_rgb(255, 220, 90)) : make_colour_rgb(222, 230, 250));
        draw_roundrect_ext(_x - _w / 2, _y + _d, _x + _w / 2, _y + 19 + _d * 0.6, 8, 8, false);
        draw_set_colour(c_white);
        fit_text(_x, _y + 3 + _d, _text, 0.36, _w - 6, c_white);
        if (!_on || !_vain) return;
        draw_set_colour(make_colour_rgb(255, 40, 50));
        draw_line_width(_x - 14, _y + 1, _x + 14, _y + 24, 4);
        draw_line_width(_x - 14, _y + 24, _x + 14, _y + 1, 4);
        draw_set_colour(c_white);
    };

    /// Text in the middle of _x, as big as _scale, or smaller to be no wider than _wide.
    static fit_text = function(_x, _y, _text, _scale, _wide, _col)
    {
        draw_set_font(obj_game.font_hud);
        var _s = min(_scale, _wide / max(1, string_width(string_upper(_text))));
        hud_text(_x, _y + (_scale - _s) * 14, _text, _s, fa_center, _col);
    };
}

/// Event _ev is past its pages: now it starts.
function xmas_howto_end(_ev)
{
    if (is_undefined(_ev) || is_undefined(_ev.howto)) return;
    _ev.howto.free();
    _ev.howto = undefined;
}

/// Draws the pages of event _ev. False if it shows none (any more).
function xmas_howto_draw(_ev)
{
    if (is_undefined(_ev.howto)) return false;
    if (!touch_device()) { _ev.howto.draw(); return true; }
    if (obj_game.net_mode == "") return false;
    xmas_howto_wait_draw(_ev.howto);
    return true;
}

/// On a phone or a tablet: no page, only that the friend is reading.
function xmas_howto_wait_draw(_h)
{
    var _c1 = make_colour_rgb(14, 12, 44), _c2 = make_colour_rgb(44, 40, 104);
    draw_rectangle_colour(0, 0, 640, 360, _c1, _c1, _c2, _c2, false);
    for (var _i = 0; _i < 4; _i++) xmas_lights(_i * 160, 4, _i * 160 + 160, 4, 10, 9);
    xmas_rainbow_text(320, 120, _h.name, 0.62);
    // (Two phones are through in a moment: nothing to say then.)
    if (_h.t > 20) body_text(320, 190, "Your friend is reading how to play. It starts right after that!", make_colour_rgb(160, 255, 140), fa_center);
}

/// One step of the pages of event _ev, on one PC. False if it shows none (any more).
function xmas_howto_step(_ev, _menu)
{
    if (is_undefined(_ev.howto)) return false;
    if (touch_device()) { xmas_howto_end(_ev); return false; }
    if (_ev.howto.step(_menu)) xmas_howto_end(_ev);
    return true;
}

/// The same online. Each player reads at their own speed, and the host starts the game when both are through.
function xmas_howto_net_step(_ev, _menu)
{
    var _h = _ev.howto;
    if (is_undefined(_h)) return false;
    with (obj_game)
    {
        // (Esc while this player waits for the friend: not a moment after it skipped the pages.)
        if (_menu.back && _h.passed && _h.t > HOWTO_SKIP) { xmas_event_net_leave(_ev); return true; }
        var _through = false;
        if (!touch_device()) _through = _h.step(_menu);
        else if (_h.passed) _h.t++;
        else { _h.passed = true; _h.t = 0; _through = true; }
        if (_through) net_event({ t: "xw", k: "learnt", n: _ev.serial });
        if (net_mode != "host" || !_h.passed || !_h.friend_passed) return true;
        net_event({ t: "xw", k: "begin", n: _ev.serial });
        xmas_howto_end(_ev);
    }
    return true;
}

/// What the other PC says about the pages of event _ev. False if _e is about something else.
function xmas_howto_net_event(_ev, _e)
{
    if (_e.k != "learnt" && _e.k != "begin") return false;
    if (is_undefined(_ev.howto)) return true;
    if (_e.k == "learnt") { _ev.howto.friend_passed = true; return true; }
    xmas_howto_end(_ev);
    // (The host began a little earlier: this way GO comes at the same moment.)
    _ev.t = _ev.late();
    return true;
}
