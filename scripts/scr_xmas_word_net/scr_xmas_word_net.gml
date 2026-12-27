/// LETTER HISS-TERIA ONLINE: the word contest (scr_xmas_word) on two PCs, over the game's own online link
/// (see "Online game" in obj_game's Create, and scr_net). The host is player 1, its friend player 2.
///
/// HissWordOnline is the ordinary contest (HissWord), with some of its functions put in the place of the
/// ordinary ones, so the levels and the rules are in scr_xmas_word only. Who does what:
///  - each PC moves its own snake, so its keys answer at once, and decides what touches it (a bee, the
///    Queen, snow-honey, a ghost, the worm) where its player sees it;
///  - the host does the rest: letters, flowers, pumpkins, bees, ghosts, the Queen, the worm, Mango, his honey and the mushroom. About
///    30 times a second it sends them all, and the friend's PC only moves them on in between;
///  - so the friend's snake asks for a letter (or the mushroom), and the host gives it to whoever was first.
///    Meanwhile it's already on its way into the mouth there. Both PCs fill the words from the host's "take".
/// What must not get lost goes as the game's own numbered events, all { t: "xw", k: what }. Sounds and bits
/// of snow go along in the packets (fx), a few times each, as it doesn't matter if one gets lost.
///
/// Changing scr_xmas_word: new things in a level work online by themselves if they're only platforms, words,
/// numbers and the kinds of things there are. Something new that moves or can be taken needs its part here, in
/// write_world, read_world and a step_... of its own. In both cases raise NET_VERSION (scr_net): the two
/// copies have to have the same levels.
#macro XWORD_MARK 0x5857        // the last two bytes of a packet with a part of the contest
#macro XWORD_VERSION 4          // the oldest NET_VERSION that can play it (raise it with NET_VERSION, when levels change)
#macro XWORD_ASK 45             // steps the friend's PC waits for an answer about something it took
#macro XWORD_FX_STEPS 8         // steps a sound or a bit of snow is sent again
#macro XWORD_NONE 65535

/// Sets it up, once (obj_game, from xmas_net_init).
function xmas_word_net_init()
{
    xmas.word_serial = 0;       // counts the contests, so a packet of an old one is known
    // (In a contest there's no level to send. See also xmas_word_net_write.)
    xmas.write_world = net_write_world;
    net_write_world = function(_b) { if (state != "xword") xmas.write_world(_b); };
}

/// The online contest that is on now, or undefined.
function xmas_word_online()
{
    if (obj_game.state != "xword" || obj_game.net_mode == "") return undefined;
    var _c = obj_game.xmas.contest;
    return (is_struct(_c) && variable_struct_exists(_c, "serial")) ? _c : undefined;
}

/// True if the friend's copy of the game doesn't know this contest (or has other levels).
function xmas_word_net_old() { return obj_game.net.peer_version < XWORD_VERSION; }

/// The host starts a contest in level _at: from the room (_fresh: nobody has won a level yet), or after another.
function xmas_word_net_begin(_at, _fresh = true)
{
    with (obj_game)
    {
        if (_at >= array_length(xmas_word_levels())) return;
        if (xmas_word_net_old()) { play_sfx(sfx.wrong); return; }
        xmas.word_serial++;
        var _word = xmas_word_pick(_at);
        net_event({ t: "xw", k: "start", n: xmas.word_serial, l: _at, w: _word, c: character, f: _fresh });
        xmas_word_net_open(character, _at, _word, xmas.word_serial, _fresh);
    }
}

/// Both PCs: the contest begins. _first: the host's snake.
function xmas_word_net_open(_first, _at, _word, _serial, _fresh)
{
    with (obj_game)
    {
        if (net_pause_me || net_pause_peer) audio_resume_all();
        net_pause_me = false;
        net_pause_peer = false;
        if (_fresh) xmas.word_won = [];
        xmas.contest = new HissWordOnline(_first, _at, _word, _serial);
        state = "xword";
        xmas_games_music(1.06);
    }
}

/// Both PCs: back to the room, still connected.
function xmas_word_net_close()
{
    with (obj_game)
    {
        if (net_pause_me || net_pause_peer) audio_resume_all();
        net_pause_me = false;
        net_pause_peer = false;
        if (music_id != -1) audio_sound_pitch(music_id, 1);
        xmas_word_free();
        state = "online";
        online_mode = "room";
    }
}

/// Every step (obj_game, before net_update): the contest ends if the connection is lost.
function xmas_word_net_check()
{
    if (state != "xword" || net_mode == "" || net.state == "connected") return;
    if (music_id != -1) audio_sound_pitch(music_id, 1);
    audio_resume_all();
    xmas_word_free();
    state = "netlost";
    stop_music();
}

/// One step of an online contest: playing, paused or on its results. It carries on while this player
/// writes in the chat (xmas_word_net_idle), as the friend's game does.
function xmas_word_net_step(_menu, _pause)
{
    with (obj_game)
    {
        var _c = xmas.contest, _was = _c.paused;
        _c.paused = net_pause_me || net_pause_peer;
        if (_c.paused != _was) { if (_c.paused) audio_pause_all(); else audio_resume_all(); }
        if (_c.paused)
        {
            if (keyboard_check_pressed(ord("Q")) || any_pad_pressed(gp_select))
            {
                audio_resume_all();
                if (music_id != -1) audio_sound_pitch(music_id, 1);
                xmas_word_free();
                net_leave();
            }
            else if (net_pause_me && (_pause || _menu.ok)) net_pause(false);
            return;
        }
        if (_c.crown_t > 0)
        {
            // The champion's page: after it either player goes back to the room with both.
            _c.clock++;
            _c.step_champion();
            if (_c.crown_t >= CROWN_ROLL + 90 && (_menu.ok || _menu.back)) xmas_word_net_leave(_c);
            return;
        }
        if (_c.phase != "over")
        {
            if (_pause) net_pause(true); else _c.step();
            return;
        }
        _c.over_t++;
        _c.clock++;
        _c.move_bits();
        // (Not straight away: Enter's helpers, Space and A, are Jump too.)
        if (_c.over_t <= 70) return;
        if (_c.is_last())
        {
            // (Nobody leaves before the champion is known.)
            if (_menu.back || (_menu.ok && net_mode == "host")) { _c.send({ k: "crown" }); _c.crown(); }
        }
        else if (_menu.back) xmas_word_net_leave(_c);
        else if (_menu.ok && net_mode == "host")
        {
            play_sfx(sfx.select);
            xmas_word_net_begin(_c.level_at + 1, false);
        }
    }
}

/// This player goes back to the room, and the other one with it. (obj_game)
function xmas_word_net_leave(_c)
{
    play_sfx(sfx.select);
    net_event({ t: "xw", k: "room", n: _c.serial });
    xmas_word_net_close();
}

/// The same step while the chat or a note has the keyboard (obj_game).
function xmas_word_net_idle()
{
    if (!is_undefined(xmas_word_online())) xmas_word_net_step({ ok: false, back: false }, false);
}

/// Event _e of the contest, from the other PC (obj_game).
function xmas_word_net_event(_e)
{
    if (_e.k == "start")
    {
        if (net_mode != "client") return;
        if (!xmas.on) xmas_setup();
        xmas_word_net_open(_e.c, _e.l, _e.w, _e.n, _e.f);
        return;
    }
    var _c = xmas_word_online();
    if (is_undefined(_c) || _c.serial != _e.n) return;
    if (_e.k == "room") xmas_word_net_close(); else _c.heard(_e);
}

/// Adds the contest's part to a packet of _size bytes in _b (from _off). Returns its new size. (obj_game)
function xmas_word_net_write(_b, _off, _size)
{
    var _c = xmas_word_online();
    if (is_undefined(_c)) return _size;
    buffer_poke(_b, _off, buffer_u8, 2);        // (a packet without a level: see net_receive)
    var _from = _off + _size;
    buffer_seek(_b, buffer_seek_start, _from);
    buffer_write(_b, buffer_u16, _c.serial);
    buffer_write(_b, buffer_u32, net_tick_no);
    _c.write_snake(_b);
    _c.write_fx(_b);
    if (net_mode == "host") _c.write_world(_b);
    buffer_write(_b, buffer_u16, buffer_tell(_b) - _from);
    buffer_write(_b, buffer_u16, XWORD_MARK);
    return buffer_tell(_b) - _off;
}

/// Reads the contest's part of a packet, if it has one. (obj_game)
function xmas_word_net_read(_b, _off, _size)
{
    var _c = xmas_word_online();
    if (is_undefined(_c) || _size < 20) return;
    var _end = _off + _size - 4;
    if (buffer_peek(_b, _end + 2, buffer_u16) != XWORD_MARK) return;
    var _len = buffer_peek(_b, _end, buffer_u16);
    if (_len > _size - 4) return;
    buffer_seek(_b, buffer_seek_start, _end - _len);
    if (buffer_read(_b, buffer_u16) != _c.serial) return;
    var _tick = buffer_read(_b, buffer_u32);
    if (_tick <= _c.peer_tick) return;          // (late)
    _c.peer_tick = _tick;
    _c.read_snake(_b);
    _c.read_fx(_b);
    if (net_mode == "client") _c.read_world(_b);
}

/// A contest on two PCs. _serial: its number (the rest as for HissWord; _first is the host's snake).
/// The word_... are HissWord's own functions, for use in those that take their place.
function HissWordOnline(_first, _at, _word, _serial) : HissWord(_first, _at, _word) constructor
{
    serial = _serial;
    is_host = obj_game.net_mode == "host";
    me = obj_game.my_pid;       // this PC's snake
    peer_tick = -1;             // the newest packet read
    peer_new = true;            // friend: nothing read yet
    clock = 0;                  // steps, all in all (t starts again with each phase)
    skip = false;               // host: the friend pressed Jump at the notice
    next_id = 1;                // host: the number of the next letter, bee...
    asked = {};                 // friend: what it took, until the host has answered: its key -> when that's overdue
    fx = [];                    // to send: { s: number, at: clock, name (a sound) or x, y, n, col, force (snow) }
    fx_no = 0;                  // the last one's number, and the last one heard
    fx_heard = 0;
    fx_on = false;              // whether what is heard and seen now goes to the other PC too
    var _peer = snakes[1 - me];
    _peer.net_x = _peer.x;      // where the other PC says its snake is
    _peer.net_y = _peer.y;
    _peer.net_t = 0;            // steps since it did

    static states = ["shut", "stir", "open", "shutting"];
    static queen_states = ["away", "coming", "hunt", "aim", "dash", "leave"];
    static worm_states = ["down", "warn", "up", "stay", "sink"];

    /// Tells the other PC event _e.
    static send = function(_e) { _e.t = "xw"; _e.n = serial; obj_game.net_event(_e); };

    /// Does _f, and what is heard and seen in it goes to the other PC (_on), or not.
    static with_fx = function(_on, _f, _a = undefined, _b = undefined)
    {
        var _was = fx_on;
        fx_on = _on;
        _f(_a, _b);
        fx_on = _was;
    };

    /// The number of a letter, bee, honey, mushroom, pumpkin or ghost (host).
    static id_of = function(_o)
    {
        if (!variable_struct_exists(_o, "nid")) { _o.nid = next_id; next_id = next_id mod 60000 + 1; }
        return _o.nid;
    };

    static find_id = function(_list, _id)
    {
        for (var _i = 0; _i < array_length(_list); _i++) if (_list[_i][$ "nid"] == _id) return _i;
        return -1;
    };

    // ---------- Sounds and snow ----------

    word_sound = sound;
    sound = function(_name)
    {
        if (fx_on) array_push(fx, { s: ++fx_no, at: clock, name: _name });
        word_sound(_name);
    };

    word_puff = puff;
    puff = function(_x, _y, _n, _col = c_white, _force = 2.4)
    {
        if (fx_on) array_push(fx, { s: ++fx_no, at: clock, name: "", x: _x, y: _y, n: _n, col: _col, force: _force });
        word_puff(_x, _y, _n, _col, _force);
    };

    static write_fx = function(_b)
    {
        while (array_length(fx) > 0 && (clock - fx[0].at > XWORD_FX_STEPS || array_length(fx) > 40)) array_delete(fx, 0, 1);
        buffer_write(_b, buffer_u8, array_length(fx));
        for (var _i = 0; _i < array_length(fx); _i++)
        {
            var _f = fx[_i];
            buffer_write(_b, buffer_u32, _f.s);
            buffer_write(_b, buffer_string, _f.name);
            if (_f.name != "") continue;
            buffer_write(_b, buffer_s16, round(_f.x));
            buffer_write(_b, buffer_s16, round(_f.y));
            buffer_write(_b, buffer_u8, _f.n);
            buffer_write(_b, buffer_u32, _f.col);
            buffer_write(_b, buffer_u8, round(_f.force * 20));
        }
    };

    static read_fx = function(_b)
    {
        repeat (buffer_read(_b, buffer_u8))
        {
            var _s = buffer_read(_b, buffer_u32), _name = buffer_read(_b, buffer_string), _new = _s > fx_heard;
            if (_new) fx_heard = _s;
            if (_name != "") { if (_new && variable_struct_exists(obj_game.sfx, _name)) word_sound(_name); continue; }
            var _x = buffer_read(_b, buffer_s16), _y = buffer_read(_b, buffer_s16), _n = buffer_read(_b, buffer_u8);
            var _col = buffer_read(_b, buffer_u32), _force = buffer_read(_b, buffer_u8) / 20;
            if (_new) word_puff(_x, _y, _n, _col, _force);
        }
    };

    // ---------- The snakes ----------

    here = function(_p) { return _p.pid == me; };
    key_set = function(_p) { return "p1"; };
    controls = function(_p)
    {
        if (_p.pid == me) return read_controls(0, 1);
        return { left: false, right: false, down: false, jump_pressed: skip, jump_held: false, tongue: false };
    };
    label = function(_pid) { return (_pid == me) ? "YOU" : "FRIEND"; };

    // (What a snake says comes with the rest of it.)
    word_tell = tell;
    tell = function(_p, _text, _col = c_white, _time = 60) { if (_p.pid == me) word_tell(_p, _text, _col, _time); };

    word_step = step;
    step = function() { clock++; word_step(); };

    word_move = move;
    move = function(_p)
    {
        if (_p.pid != me) { move_peer(_p); return; }
        if (is_host) { with_fx(true, word_move, _p); return; }
        var _bees = array_concat(bees, []), _ghosts = array_concat(ghosts, []);
        with_fx(true, word_move, _p);
        ask_touched(_bees, _ghosts);
    };

    /// The other PC's snake, on its way to where it was last seen going.
    static move_peer = function(_p)
    {
        if (_p.note_t > 0) _p.note_t--;
        if (_p.blink > 0) _p.blink--; else if (irandom(180) == 0) _p.blink = 8;
        if (++_p.net_t < 8 && _p.out_t == 0)
        {
            _p.net_x = clamp(_p.net_x + _p.vx, wall_l + 10, wall_r - 10);
            // (Over the river there's no floor.)
            if (!_p.ground) _p.net_y = min(_p.net_y + _p.vy, floor_y + ((abs(_p.net_x - view_w / 2) < river) ? 12 : -12));
        }
        _p.x = lerp(_p.x, _p.net_x, 0.5);
        _p.y = lerp(_p.y, _p.net_y, 0.5);
        body(_p);
    };

    static write_snake = function(_b)
    {
        var _p = snakes[me];
        buffer_write(_b, buffer_f32, _p.x);
        buffer_write(_b, buffer_f32, _p.y);
        buffer_write(_b, buffer_f32, _p.vx);
        buffer_write(_b, buffer_f32, _p.vy);
        buffer_write(_b, buffer_s8, _p.facing);
        buffer_write(_b, buffer_u8, _p.ground ? 1 : 0);
        buffer_write(_b, buffer_u8, _p.tongue_t);
        buffer_write(_b, buffer_u16, round(_p.tongue_len));
        buffer_write(_b, buffer_u16, _p.tongue_max);
        buffer_write(_b, buffer_u16, _p.honey_t);
        buffer_write(_b, buffer_u16, _p.honey_cd);
        buffer_write(_b, buffer_u16, _p.out_t);
        buffer_write(_b, buffer_u16, _p.safe_t);
        buffer_write(_b, buffer_u16, _p.fast_t);
        buffer_write(_b, buffer_u16, _p.long_t);
        buffer_write(_b, buffer_u16, _p.swap_t);
        buffer_write(_b, buffer_u16, _p.swap_cd);
        buffer_write(_b, buffer_u8, _p.dipped ? 1 : 0);
        buffer_write(_b, buffer_u16, _p.note_t);
        buffer_write(_b, buffer_u32, _p.note_col);
        buffer_write(_b, buffer_string, (_p.note_t > 0) ? _p.note : "");
    };

    static read_snake = function(_b)
    {
        var _p = snakes[1 - me];
        _p.net_x = buffer_read(_b, buffer_f32);
        _p.net_y = buffer_read(_b, buffer_f32);
        _p.net_t = 0;
        _p.vx = buffer_read(_b, buffer_f32);
        _p.vy = buffer_read(_b, buffer_f32);
        _p.facing = buffer_read(_b, buffer_s8);
        _p.ground = buffer_read(_b, buffer_u8) == 1;
        _p.tongue_t = buffer_read(_b, buffer_u8);
        _p.tongue_len = buffer_read(_b, buffer_u16);
        _p.tongue_max = buffer_read(_b, buffer_u16);
        _p.honey_t = buffer_read(_b, buffer_u16);
        _p.honey_cd = buffer_read(_b, buffer_u16);
        _p.out_t = buffer_read(_b, buffer_u16);
        _p.safe_t = buffer_read(_b, buffer_u16);
        _p.fast_t = buffer_read(_b, buffer_u16);
        _p.long_t = buffer_read(_b, buffer_u16);
        _p.swap_t = buffer_read(_b, buffer_u16);
        _p.swap_cd = buffer_read(_b, buffer_u16);
        _p.dipped = buffer_read(_b, buffer_u8) == 1;
        _p.note_t = buffer_read(_b, buffer_u16);
        _p.note_col = buffer_read(_b, buffer_u32);
        _p.note = buffer_read(_b, buffer_string);
    };

    // ---------- Taking things ----------

    // The host decides, and both fill the word.
    word_take = take;
    take = function(_p, _l)
    {
        if (winner >= 0) return;
        if (!is_host) { ask("l", _l, { k: "want", b: true }); return; }
        send({ k: "take", p: _p.pid, ch: _l.ch, x: round(_l.x), y: round(_l.y) });
        with_fx(false, word_take, _p, _l);
    };

    word_eat_shroom = eat_shroom;
    eat_shroom = function(_p, _kind)
    {
        send({ k: "ate", p: _p.pid, s: _kind });
        with_fx(false, word_eat_shroom, _p, _kind);
    };

    word_sting = sting;
    sting = function(_p, _text = "OUCH!", _sound = "hurt")
    {
        word_sting(_p, _text, _sound);
        if (!is_host) send({ k: "stung" });
    };

    // The host knows what jumps out of a pumpkin. (But who was tricked says so itself.)
    word_open_treat = open_treat;
    open_treat = function(_k, _p)
    {
        if (is_host) { word_open_treat(_k, _p); return; }
        _k.open = true;
        _k.t = 0;
        if (_k.trick) tell(_p, "TRICK!", make_colour_rgb(190, 255, 120), 60);
        ask("t", _k, { k: "treat" });
    };

    /// The friend's PC: _o was taken there. The host is told, and what it still says about it doesn't count
    /// for a while. _kind: l, b, h, s, t or g (letter, bee, honey, mushroom, pumpkin, ghost).
    static ask = function(_kind, _o, _e)
    {
        var _id = _o[$ "nid"];
        if (is_undefined(_id)) return;
        asked[$ _kind + string(_id)] = clock + XWORD_ASK;
        _e.i = _id;
        send(_e);
    };

    static is_asked = function(_kind, _id) { return (asked[$ _kind + string(_id)] ?? -1) > clock; };

    /// The friend's PC: asks for what its tongue has just touched. _bees, _ghosts: those there were before.
    static ask_touched = function(_bees, _ghosts)
    {
        for (var _i = 0; _i < array_length(letters); _i++)
        {
            var _l = letters[_i];
            if (_l.by_pid == me && !variable_struct_exists(_l, "mine")) { _l.mine = true; ask("l", _l, { k: "want", b: false }); }
        }
        for (var _i = 0; _i < array_length(_bees); _i++) if (!array_contains(bees, _bees[_i])) ask("b", _bees[_i], { k: "bee" });
        for (var _i = 0; _i < array_length(_ghosts); _i++) if (!array_contains(ghosts, _ghosts[_i])) ask("g", _ghosts[_i], { k: "ghost" });
        if (!is_undefined(shroom) && shroom.by_pid == me && !variable_struct_exists(shroom, "mine")) { shroom.mine = true; ask("s", shroom, { k: "shroom" }); }
    };

    /// An event from the other PC.
    static heard = function(_e)
    {
        switch (_e.k)
        {
            // ----- from the host -----
            case "take":
                word_take(snakes[_e.p], { ch: _e.ch, x: _e.x, y: _e.y });
                break;
            case "ate":
                word_eat_shroom(snakes[_e.p], _e.s);
                break;

            // ----- from either -----
            case "crown": if (crown_t == 0) crown(); break;

            // ----- from the friend -----
            case "skip": skip = true; break;
            case "stung": let_go(snakes[1]); break;
            case "queen": if (queen.state != "away" && queen.state != "leave") queen_leaves(); break;
            case "want":
                if (phase != "go" || winner >= 0) break;
                var _i = find_id(letters, _e.i);
                if (_i < 0 || letters[_i].by_pid >= 0) break;       // (too late)
                if (!_e.b) { letters[_i].by_pid = 1; break; }
                var _l = letters[_i];
                array_delete(letters, _i, 1);
                take(snakes[1], _l);
                break;
            case "bee":
                var _k = find_id(bees, _e.i);
                if (_k >= 0) { array_delete(bees, _k, 1); bee_t = max(bee_t, BEE_AFTER); }
                break;
            case "ghost":
                var _g = find_id(ghosts, _e.i);
                if (_g >= 0) array_delete(ghosts, _g, 1);
                break;
            case "treat":
                var _t = find_id(treats, _e.i);
                if (phase == "go" && winner < 0 && _t >= 0 && !treats[_t].open) with_fx(true, open_treat, treats[_t], snakes[1]);
                break;
            case "worm": if (worm.state == "up" || worm.state == "stay") worm_sinks(); break;
            case "honey":
                var _h = find_id(honeys, _e.i);
                if (_h >= 0) array_delete(honeys, _h, 1);
                break;
            case "shroom":
                if (!is_undefined(shroom) && shroom[$ "nid"] == _e.i && shroom.by_pid < 0) shroom.by_pid = 1;
                break;
        }
    };

    // ---------- The world: the host's steps, and the friend's ----------

    word_step_notice = step_notice;
    word_step_letters = step_letters;
    word_step_mango = step_mango;
    word_step_honeys = step_honeys;
    word_step_bees = step_bees;
    word_step_queen = step_queen;
    word_step_ghosts = step_ghosts;
    word_step_worm = step_worm;
    word_step_shroom = step_shroom;

    if (is_host)
    {
        step_letters = function() { with_fx(true, word_step_letters); };
        step_mango = function() { with_fx(true, word_step_mango); };
        step_honeys = function() { with_fx(true, word_step_honeys); };
        step_bees = function() { with_fx(true, word_step_bees); };
        step_queen = function() { with_fx(true, word_step_queen); };
        step_ghosts = function() { with_fx(true, word_step_ghosts); };
        step_worm = function() { with_fx(true, word_step_worm); };
        step_shroom = function() { with_fx(true, word_step_shroom); };
    }
    else
    {
        step_notice = function()
        {
            // (Until the host says it's over: see read_world.)
            if (t == 1) sound("guard");
            if (t >= 90 && !skip && controls(snakes[me]).jump_pressed) { skip = true; send({ k: "skip" }); }
        };

        step_letters = function()
        {
            for (var _i = 0; _i < array_length(flowers); _i++) flowers[_i].t++;
            for (var _i = 0; _i < array_length(treats); _i++) treats[_i].t++;
            for (var _i = 0; _i < array_length(letters); _i++)
            {
                var _l = letters[_i];
                _l.age++;
                _l.bob += 0.06;
                if (_l.by_pid < 0) _l.y = _l.by + sin(_l.bob) * 3; else to_mouth(_l, 6);
            }
        };

        step_mango = function()
        {
            var _m = mango, _face = _m.face;
            _m.s = lerp(_m.s, _m[$ "net_s"] ?? _m.s, 0.4);
            place_mango();
            if (_m.roof) _m.face = _face;
        };

        step_honeys = function()
        {
            for (var _i = array_length(honeys) - 1; _i >= 0; _i--)
            {
                var _h = honeys[_i], _hit = false;
                _h.age++;
                _h.vy += 0.3;
                _h.x += _h.vx;
                _h.y += _h.vy;
                fx_on = true;
                _hit = honey_meets(_h);
                fx_on = false;
                if (_hit) { ask("h", _h, { k: "honey" }); array_delete(honeys, _i, 1); }
            }
        };

        step_bees = function()
        {
            if (bee_t > 0) bee_t--;
            for (var _i = 0; _i < array_length(bees); _i++)
            {
                var _b = bees[_i];
                _b.grow = min(1, _b.grow + 0.05);
                glide(_b);
                with_fx(true, bee_meets, _b);
            }
        };

        step_queen = function()
        {
            var _q = queen;
            _q.t++;
            _q.stay--;
            if (_q.state == "away") return;
            glide(_q);
            // (As for the host, she can't sting on her way in or out.)
            if (_q.state == "coming" || _q.state == "leave") return;
            with_fx(true, queen_meets);
            if (_q.state == "leave") send({ k: "queen" });
        };

        step_ghosts = function()
        {
            for (var _i = array_length(ghosts) - 1; _i >= 0; _i--)
            {
                var _g = ghosts[_i];
                _g.t++;
                glide(_g);
                if (_g.t < 45) continue;        // (it's still rising out of the pumpkin)
                fx_on = true;
                var _hit = ghost_meets(_g);
                fx_on = false;
                if (_hit) { ask("g", _g, { k: "ghost" }); array_delete(ghosts, _i, 1); }
            }
        };

        step_worm = function()
        {
            worm.t++;
            worm_rise();
            if (worm.state == "down" || worm.state == "warn") return;
            fx_on = true;
            var _got = worm_meets();
            fx_on = false;
            if (_got) { asked[$ "w0"] = clock + XWORD_ASK; send({ k: "worm" }); }
        };

        step_shroom = function()
        {
            if (is_undefined(shroom)) return;
            shroom.age++;
            if (shroom.by_pid >= 0) to_mouth(shroom, 18);
        };
    }

    /// _o is on a tongue: into the mouth, _dy below the snake's middle.
    static to_mouth = function(_o, _dy)
    {
        var _p = snakes[_o.by_pid];
        _o.x = lerp(_o.x, mouth_x(_p), 0.3);
        _o.y = lerp(_o.y, _p.y + _dy, 0.3);
    };

    /// Bee, ghost or Queen _b moves on to where the host has it.
    static glide = function(_b)
    {
        if (++_b.net_t < 8) { _b.net_x += _b.vx; _b.net_y += _b.vy; }
        _b.x = lerp(_b.x, _b.net_x, 0.4);
        _b.y = lerp(_b.y, _b.net_y, 0.4);
    };

    static glide_to = function(_b, _x, _y, _vx, _vy)
    {
        _b.net_x = _x;
        _b.net_y = _y;
        _b.net_t = 0;
        _b.vx = _vx;
        _b.vy = _vy;
        if (point_distance(_b.x, _b.y, _x, _y) > 120) { _b.x = _x; _b.y = _y; }
    };

    static write_flight = function(_b, _o)
    {
        buffer_write(_b, buffer_f32, _o.x);
        buffer_write(_b, buffer_f32, _o.y);
        buffer_write(_b, buffer_f32, _o.vx);
        buffer_write(_b, buffer_f32, _o.vy);
    };

    /// The host's world, for the friend's PC.
    static write_world = function(_b)
    {
        buffer_write(_b, buffer_u16, max(0, notice_t));

        buffer_write(_b, buffer_u8, array_length(letters));
        for (var _i = 0; _i < array_length(letters); _i++)
        {
            var _l = letters[_i];
            buffer_write(_b, buffer_u16, id_of(_l));
            buffer_write(_b, buffer_u8, ord(_l.ch));
            buffer_write(_b, buffer_s16, round(_l.hx));
            buffer_write(_b, buffer_s16, round(_l.by));
            buffer_write(_b, buffer_u16, _l.age);
            buffer_write(_b, buffer_s8, _l.by_pid);
        }
        buffer_write(_b, buffer_u8, array_length(flowers));
        for (var _i = 0; _i < array_length(flowers); _i++)
        {
            var _f = flowers[_i];
            buffer_write(_b, buffer_u8, array_get_index(states, _f.state));
            buffer_write(_b, buffer_s16, min(_f.t, 30000));
            buffer_write(_b, buffer_u16, is_undefined(_f.letter) ? XWORD_NONE : id_of(_f.letter));
        }

        buffer_write(_b, buffer_f32, mango.s);
        buffer_write(_b, buffer_s8, mango.face);
        buffer_write(_b, buffer_u8, mango.aim_t);
        buffer_write(_b, buffer_u8, mango.show_t);
        buffer_write(_b, buffer_u8, array_length(honeys));
        for (var _i = 0; _i < array_length(honeys); _i++)
        {
            buffer_write(_b, buffer_u16, id_of(honeys[_i]));
            write_flight(_b, honeys[_i]);
            buffer_write(_b, buffer_u16, honeys[_i].age);
        }

        buffer_write(_b, buffer_u16, clamp(bee_t, 0, 60000));
        buffer_write(_b, buffer_u8, array_length(bees));
        for (var _i = 0; _i < array_length(bees); _i++)
        {
            buffer_write(_b, buffer_u16, id_of(bees[_i]));
            write_flight(_b, bees[_i]);
            buffer_write(_b, buffer_s8, bees[_i].face);
        }

        buffer_write(_b, buffer_u8, array_get_index(queen_states, queen.state));
        if (queen.state != "away")
        {
            write_flight(_b, queen);
            buffer_write(_b, buffer_u16, queen.t);
            buffer_write(_b, buffer_s16, queen.stay);
            buffer_write(_b, buffer_s8, queen.face);
            buffer_write(_b, buffer_f32, queen.ang);
            buffer_write(_b, buffer_s16, round(queen.gap));
            buffer_write(_b, buffer_u8, queen.visits);
        }

        if (level.treats)
        {
            buffer_write(_b, buffer_u8, array_length(treats));
            for (var _i = 0; _i < array_length(treats); _i++)
            {
                var _k = treats[_i];
                buffer_write(_b, buffer_u16, id_of(_k));
                buffer_write(_b, buffer_s16, round(_k.x));
                buffer_write(_b, buffer_s16, round(_k.y));
                buffer_write(_b, buffer_u16, _k.t);
                buffer_write(_b, buffer_u8, (_k.trick ? 1 : 0) + (_k.open ? 2 : 0));
            }
            buffer_write(_b, buffer_u8, array_length(ghosts));
            for (var _i = 0; _i < array_length(ghosts); _i++)
            {
                buffer_write(_b, buffer_u16, id_of(ghosts[_i]));
                write_flight(_b, ghosts[_i]);
                buffer_write(_b, buffer_u16, ghosts[_i].t);
                buffer_write(_b, buffer_s8, ghosts[_i].face);
            }
        }
        if (river > 0)
        {
            buffer_write(_b, buffer_u8, array_get_index(worm_states, worm.state));
            buffer_write(_b, buffer_u16, min(worm.t, 60000));
            buffer_write(_b, buffer_s8, worm.side);
        }

        buffer_write(_b, buffer_u16, is_undefined(shroom) ? XWORD_NONE : id_of(shroom));
        if (!is_undefined(shroom))
        {
            buffer_write(_b, buffer_s16, round(shroom.hx));
            buffer_write(_b, buffer_s16, round(shroom.hy));
            buffer_write(_b, buffer_u16, shroom.age);
            buffer_write(_b, buffer_s8, shroom.by_pid);
            buffer_write(_b, buffer_u8, (shroom.kind == "pepper") ? 1 : 0);
        }
    };

    /// Whose tongue has a thing, as the host says (_by), seen from the friend's PC: not a stung snake's.
    static holder = function(_by) { return (_by == me && snakes[me].out_t > 0) ? -1 : _by; };

    /// The friend's PC: the world, as the host has it now.
    static read_world = function(_b)
    {
        var _notice = buffer_read(_b, buffer_u16);
        if (notice_t > 0)
        {
            if (_notice > 0) { notice_t = _notice; return; }
            notice_t = 1;
            word_step_notice();         // (it's over: the countdown begins)
        }
        if (winner >= 0) return;

        // The letters: known ones stay as they are, but for who has them.
        var _all = [];
        repeat (buffer_read(_b, buffer_u8))
        {
            var _id = buffer_read(_b, buffer_u16), _ch = chr(buffer_read(_b, buffer_u8)), _x = buffer_read(_b, buffer_s16), _y = buffer_read(_b, buffer_s16);
            var _age = buffer_read(_b, buffer_u16), _by = holder(buffer_read(_b, buffer_s8)), _at = find_id(letters, _id);
            var _wait = is_asked("l", _id) && _by < 0 && snakes[me].out_t == 0;
            if (_at < 0)
            {
                if (_wait) continue;    // (taken here, and the host doesn't know yet)
                array_push(_all, { nid: _id, ch: _ch, x: _x, y: _y, hx: _x, by: _y, bob: random(6), age: _age, by_pid: _by, pull: 0 });
                continue;
            }
            var _l = letters[_at];
            _l.age = _age;
            if (!_wait)
            {
                if (_by < 0 && _l.by_pid >= 0) { _l.x = _l.hx; variable_struct_remove(_l, "mine"); }
                _l.by_pid = _by;
            }
            array_push(_all, _l);
        }
        letters = _all;
        // (There are as many flowers here: it's the same level.)
        var _count = buffer_read(_b, buffer_u8);
        for (var _i = 0; _i < _count; _i++)
        {
            var _f = flowers[_i], _k = -1;
            _f.state = states[buffer_read(_b, buffer_u8)];
            _f.t = buffer_read(_b, buffer_s16);
            _k = find_id(letters, buffer_read(_b, buffer_u16));
            if (_k >= 0) _f.letter = letters[_k];
            else if (_f.state != "open") _f.letter = undefined;
            else if (is_undefined(_f.letter)) _f.letter = { age: 0 };       // (open, but its letter was just taken)
        }

        mango.net_s = buffer_read(_b, buffer_f32);
        mango.face = buffer_read(_b, buffer_s8);
        mango.aim_t = buffer_read(_b, buffer_u8);
        mango.show_t = buffer_read(_b, buffer_u8);
        if (peer_new) { peer_new = false; mango.s = mango.net_s; place_mango(); }
        _all = [];
        repeat (buffer_read(_b, buffer_u8))
        {
            var _h = { nid: buffer_read(_b, buffer_u16) };
            _h.x = buffer_read(_b, buffer_f32);
            _h.y = buffer_read(_b, buffer_f32);
            _h.vx = buffer_read(_b, buffer_f32);
            _h.vy = buffer_read(_b, buffer_f32);
            _h.age = buffer_read(_b, buffer_u16);
            if (!is_asked("h", _h.nid)) array_push(_all, _h);
        }
        honeys = _all;

        bee_t = buffer_read(_b, buffer_u16);
        _all = [];
        repeat (buffer_read(_b, buffer_u8))
        {
            var _id = buffer_read(_b, buffer_u16), _x = buffer_read(_b, buffer_f32), _y = buffer_read(_b, buffer_f32);
            var _vx = buffer_read(_b, buffer_f32), _vy = buffer_read(_b, buffer_f32), _face = buffer_read(_b, buffer_s8);
            if (is_asked("b", _id)) continue;
            var _at = find_id(bees, _id);
            var _bee = (_at < 0) ? { nid: _id, x: _x, y: _y, grow: is_undefined(house) ? 1 : 0 } : bees[_at];
            glide_to(_bee, _x, _y, _vx, _vy);
            _bee.face = _face;
            array_push(_all, _bee);
        }
        bees = _all;

        queen.state = queen_states[buffer_read(_b, buffer_u8)];
        if (queen.state != "away")
        {
            var _x = buffer_read(_b, buffer_f32), _y = buffer_read(_b, buffer_f32), _vx = buffer_read(_b, buffer_f32), _vy = buffer_read(_b, buffer_f32);
            glide_to(queen, _x, _y, _vx, _vy);
            queen.t = buffer_read(_b, buffer_u16);
            queen.stay = buffer_read(_b, buffer_s16);
            queen.face = buffer_read(_b, buffer_s8);
            queen.ang = buffer_read(_b, buffer_f32);
            queen.gap = buffer_read(_b, buffer_s16);
            queen.visits = buffer_read(_b, buffer_u8);
        }

        if (level.treats) read_treats(_b);
        if (river > 0)
        {
            var _state = worm_states[buffer_read(_b, buffer_u8)], _t = buffer_read(_b, buffer_u16), _side = buffer_read(_b, buffer_s8);
            // (It got this snake: the host doesn't know yet that it sinks.)
            if (!is_asked("w", 0) || (_state != "up" && _state != "stay"))
            {
                worm.state = _state;
                worm.t = _t;
                worm.side = _side;
                worm_rise();
            }
        }

        var _id = buffer_read(_b, buffer_u16);
        if (_id == XWORD_NONE) { shroom = undefined; return; }
        var _x = buffer_read(_b, buffer_s16), _y = buffer_read(_b, buffer_s16), _age = buffer_read(_b, buffer_u16), _by = holder(buffer_read(_b, buffer_s8));
        var _kind = (buffer_read(_b, buffer_u8) == 1) ? "pepper" : "magic";
        if (is_undefined(shroom) || shroom.nid != _id) shroom = { nid: _id, x: _x, y: _y, hx: _x, hy: _y, kind: _kind, age: _age, by_pid: _by, pull: 0 };
        shroom.age = _age;
        if (is_asked("s", _id) && _by < 0 && snakes[me].out_t == 0) return;
        if (_by < 0) { shroom.x = _x; shroom.y = _y; variable_struct_remove(shroom, "mine"); }
        shroom.by_pid = _by;
    };

    /// The pumpkins and the ghosts, for the friend's PC.
    static read_treats = function(_b)
    {
        var _all = [];
        repeat (buffer_read(_b, buffer_u8))
        {
            var _id = buffer_read(_b, buffer_u16), _x = buffer_read(_b, buffer_s16), _y = buffer_read(_b, buffer_s16), _t = buffer_read(_b, buffer_u16), _bits = buffer_read(_b, buffer_u8);
            var _at = find_id(treats, _id), _open = _bits >= 2;
            // (Opened here, and the host doesn't know yet.)
            if (_at >= 0 && !_open && is_asked("t", _id)) { array_push(_all, treats[_at]); continue; }
            array_push(_all, { nid: _id, x: _x, y: _y, trick: (_bits & 1) == 1, t: _t, open: _open });
        }
        treats = _all;
        _all = [];
        repeat (buffer_read(_b, buffer_u8))
        {
            var _id = buffer_read(_b, buffer_u16), _x = buffer_read(_b, buffer_f32), _y = buffer_read(_b, buffer_f32);
            var _vx = buffer_read(_b, buffer_f32), _vy = buffer_read(_b, buffer_f32), _t = buffer_read(_b, buffer_u16), _face = buffer_read(_b, buffer_s8);
            if (is_asked("g", _id)) continue;
            var _at = find_id(ghosts, _id), _g = (_at < 0) ? { nid: _id, x: _x, y: _y } : ghosts[_at];
            if (_at < 0 && _t < 60) xmas_sfx("howl");
            glide_to(_g, _x, _y, _vx, _vy);
            _g.t = _t;
            _g.face = _face;
            array_push(_all, _g);
        }
        ghosts = _all;
    };

    // ---------- Drawing ----------

    draw_paused = function()
    {
        draw_set_colour(c_black);
        draw_set_alpha(0.5);
        draw_rectangle(0, 0, 640, 360, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        var _mine = obj_game.net_pause_me, _sn = obj_game.xmas.snakes[snakes[1 - me].who];
        hud_text(320, 140, _mine ? "PAUSED" : "WAIT!", 0.9, fa_center);
        if (obj_game.net_pause_peer) body_text(320, 184, _sn.nice + (_mine ? " has paused too: play carries on when you both do." : " has paused the game."), _sn.colour, fa_center);
        body_text(320, 206, (_mine ? xmas_hint_key("P", "Start") + ": carry on    " : "") + xmas_hint_key("Q", "Back") + ": leave the online game", c_white, fa_center);
    };

    after_crown = function() { return "THE ROOM"; };

    draw_results_keys = function(_again, _back)
    {
        if (!is_host) body_text(320, 298, "Waiting for your friend to go on...", make_colour_rgb(160, 255, 140), fa_center);
        else if ((obj_game.frame div 25) mod 2 == 0) hud_text(320, 296, xmas_hint_key("ENTER", "A") + ": " + _again, 0.42, fa_center);
        if (_back) body_text(320, 324, xmas_hint_key("Esc", "B") + ": back to the room", make_colour_rgb(190, 210, 255), fa_center);
    };
}
