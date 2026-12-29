/// BEST SERVED COLD ONLINE: the snowball duel (scr_xmas_snow) on two PCs, over the game's own online link (see
/// "Online game" in obj_game's Create, and scr_net). The host is player 1, on the left, its friend player 2.
///
/// HissSnowOnline is the ordinary duel (HissSnow), with some of its functions put in the place of the ordinary
/// ones, so the rules are in scr_xmas_snow only. Both PCs show the same screen. Who does what:
///  - each PC moves its own snake, so its keys answer at once, and about 30 times a second says how it is;
///  - the baskets go up and down by the clock (play_t), and the friend's PC keeps its clock with the host's;
///  - a served snowball flies on both PCs, from the same place at the same moment: the other PC moves it on by as
///    much as the news was late. So both see it at the same place, and it breaks on the net, a ring, a mast or the
///    ground on both without a word;
///  - the PC it was served AT decides the rest, where its player sees it: parried, in its snake's face, or in the
///    basket behind it. Meanwhile it waits in the basket on the PC of the snake that served it;
///  - the host says who won: if both baskets fill at the same moment, the one it heard of first counts.
/// What must not get lost goes as the game's own numbered events, all { t: "xw", k: what } (see "The Hiss-mas
/// Games online" in scr_xmas_net). The snow of a snow-blind snake is only on its own player's screen.
///
/// Changing scr_xmas_snow: other speeds, sizes and times work online by themselves. Something new that one snake
/// does to the other needs its part here. In both cases raise NET_VERSION (scr_net) and XSNOW_VERSION together,
/// as a snowball has to fly the same way on both PCs.
#macro XSNOW_VERSION 20         // the oldest NET_VERSION that can play it
#macro XSNOW_LATE 12            // the most steps the clock counts for a slow connection
#macro XSNOW_CATCH_UP 40        // the most steps a snowball is moved on for news that was late
#macro XSNOW_WAIT 120           // steps a snowball waits in the basket for the other PC's word

/// True if the friend's copy of the game doesn't know this duel (or has other snowballs).
function xmas_snow_net_old() { return obj_game.net.peer_version < XSNOW_VERSION; }

/// The host starts a duel: from the room (_learn: first both see how it's played), or a rematch.
function xmas_snow_net_begin(_learn = false)
{
    with (obj_game)
    {
        if (xmas_snow_net_old()) { play_sfx(sfx.wrong); return; }
        xmas.event_serial++;
        net_event({ t: "xw", k: "duel", n: xmas.event_serial, c: character, h: _learn });
        xmas_snow_net_open(character, xmas.event_serial, _learn);
    }
}

/// Both PCs: the duel begins. _first: the host's snake.
function xmas_snow_net_open(_first, _serial, _learn)
{
    with (obj_game)
    {
        xmas_event_net_carry_on();
        xmas.duel = new HissSnowOnline(_first, _serial);
        if (_learn) xmas.duel.howto = xmas_snow_howto(_first, my_pid);
        state = "xsnow";
        xmas_games_music(1.1);
    }
}

/// One step of an online duel: playing, paused or on its results.
function xmas_snow_net_step(_menu, _pause)
{
    with (obj_game)
    {
        var _d = xmas.duel;
        if (xmas_howto_net_step(_d, _menu)) return;
        if (xmas_event_net_paused(_d, _menu, _pause)) return;
        if (_d.phase != "over")
        {
            if (_pause) net_pause(true); else _d.step();
            return;
        }
        _d.over_t++;
        _d.move_bits();
        // (Not straight away: Enter's helpers, Space and A, are Jump too.)
        if (_d.over_t <= 70) return;
        if (_menu.back) xmas_event_net_leave(_d);
        else if (_menu.ok && net_mode == "host") { play_sfx(sfx.select); xmas_snow_net_begin(); }
    }
}

/// A duel on two PCs. _serial: its number (_first is the host's snake).
/// The snow_... are HissSnow's own functions, for use in those that take their place.
function HissSnowOnline(_first, _serial) : HissSnow(_first) constructor
{
    serial = _serial;
    is_host = obj_game.net_mode == "host";
    me = obj_game.my_pid;       // this PC's snake
    peer_tick = -1;             // the newest packet read
    host_t = -1;                // friend: the host's play_t now, as far as is known
    ball_no = 0;                // the number of this snake's last snowball
    var _peer = snakes[1 - me];
    _peer.net_x = _peer.x;      // where the other PC says its snake is, moved on
    _peer.net_y = _peer.y;
    _peer.net_t = 0;            // steps since it did

    /// How many steps ago the other PC sent what comes in now.
    static late = function() { return clamp(round(obj_game.net.ping_ms * 0.03), 0, XSNOW_LATE); };

    // (The friend hears of the duel a little later: this way GO comes at the same moment.)
    if (!is_host) t = late();

    /// Tells the other PC event _e.
    static send = function(_e) { _e.t = "xw"; _e.n = serial; obj_game.net_event(_e); };

    // ---------- The snakes ----------

    controls = function(_p) { return read_controls(0, 1); };
    key_set = function(_p) { return "p1"; };
    label = function(_pid) { return (_pid == me) ? "YOU" : "FRIEND"; };
    covered = function(_p) { return _p.pid == me && _p.blind_t > 0; };

    // (What a snake says comes with the rest of it.)
    snow_tell = tell;
    tell = function(_p, _text, _col = c_white, _time = 60) { if (_p.pid == me) snow_tell(_p, _text, _col, _time); };

    snow_step = step;
    step = function()
    {
        // The friend's clock goes a bit faster or slower until it's the host's.
        if (host_t >= 0 && phase == "go" && winner < 0)
        {
            var _off = host_t - play_t;
            play_t = (abs(_off) > 30) ? host_t : play_t + clamp(_off, -0.2, 0.2);
            host_t++;
        }
        snow_step();
        for (var _i = 0; _i < array_length(balls); _i++)
        {
            balls[_i].off_x *= 0.8;
            balls[_i].off_y *= 0.8;
        }
    };

    snow_move = move;
    move = function(_p) { if (_p.pid == me) snow_move(_p); else move_peer(_p); };

    /// The other PC's snake, on its way to where it was last seen going.
    static move_peer = function(_p)
    {
        if (_p.note_t > 0) _p.note_t--;
        if (_p.blink > 0) _p.blink--; else if (irandom(180) == 0) _p.blink = 8;
        if (_p.hit_t > 0) _p.hit_t--;
        if (_p.blind_t > 0) _p.blind_t--;
        if (_p.parry_safe > 0) _p.parry_safe--;
        if (_p.parry_flash > 0) _p.parry_flash--;
        if (_p.parry_t > 0) _p.parry_t = min(_p.parry_t + 1, PARRY_WIND + PARRY_TIME);
        if (_p.serve_t > 0) _p.serve_t = min(_p.serve_t + 1, SNOW_SCOOP + SNOW_TOSS - 1);
        if (++_p.net_t < 8 && _p.parry_t == 0)
        {
            var _a = from_side(_p.pid, SNOW_BACK), _b = SNOW_W / 2 - _p.side * SNOW_FRONT;
            _p.net_x = clamp(_p.net_x + _p.vx, min(_a, _b), max(_a, _b));
            if (!_p.ground)
            {
                pull(_p);
                _p.net_y = min(_p.net_y + _p.vy, SNOW_FLOOR - 12);
            }
        }
        _p.x = lerp(_p.x, _p.net_x, 0.5);
        _p.y = lerp(_p.y, _p.net_y, 0.5);
        body(_p);
    };

    static write = function(_b)
    {
        var _p = snakes[me];
        buffer_write(_b, buffer_f32, play_t);
        buffer_write(_b, buffer_f32, _p.x);
        buffer_write(_b, buffer_f32, _p.y);
        buffer_write(_b, buffer_f32, _p.vx);
        buffer_write(_b, buffer_f32, _p.vy);
        buffer_write(_b, buffer_s8, _p.facing);
        buffer_write(_b, buffer_u8, (_p.ground ? 1 : 0) + (_p.lift ? 2 : 0));
        buffer_write(_b, buffer_u8, _p.serve_t);
        buffer_write(_b, buffer_f32, _p.aim);
        buffer_write(_b, buffer_u8, _p.hit_t);
        buffer_write(_b, buffer_f32, _p.hit_x);
        buffer_write(_b, buffer_f32, _p.hit_y);
        buffer_write(_b, buffer_u8, _p.parry_t);
        buffer_write(_b, buffer_u16, _p.parry_safe);
        buffer_write(_b, buffer_u8, _p.parry_flash);
        buffer_write(_b, buffer_u16, _p.blind_t);
        buffer_write(_b, buffer_u16, _p.note_t);
        buffer_write(_b, buffer_u32, _p.note_col);
        buffer_write(_b, buffer_string, (_p.note_t > 0) ? _p.note : "");
    };

    static read = function(_b)
    {
        var _p = snakes[1 - me], _was_ground = _p.ground, _was_vy = _p.vy, _was_serve = _p.serve_t, _was_parry = _p.parry_t;
        var _clock = buffer_read(_b, buffer_f32);
        if (!is_host && _clock > 0) host_t = _clock + late();
        _p.net_x = buffer_read(_b, buffer_f32);
        _p.net_y = buffer_read(_b, buffer_f32);
        _p.net_t = 0;
        _p.vx = buffer_read(_b, buffer_f32);
        _p.vy = buffer_read(_b, buffer_f32);
        _p.facing = buffer_read(_b, buffer_s8);
        var _air = buffer_read(_b, buffer_u8);
        _p.ground = (_air & 1) != 0;
        _p.lift = (_air & 2) != 0;
        _p.serve_t = buffer_read(_b, buffer_u8);
        _p.aim = buffer_read(_b, buffer_f32);
        _p.hit_t = buffer_read(_b, buffer_u8);
        _p.hit_x = buffer_read(_b, buffer_f32);
        _p.hit_y = buffer_read(_b, buffer_f32);
        _p.parry_t = buffer_read(_b, buffer_u8);
        _p.parry_safe = buffer_read(_b, buffer_u16);
        _p.parry_flash = buffer_read(_b, buffer_u8);
        _p.blind_t = buffer_read(_b, buffer_u16);
        _p.note_t = buffer_read(_b, buffer_u16);
        _p.note_col = buffer_read(_b, buffer_u32);
        _p.note = buffer_read(_b, buffer_string);
        if (winner >= 0)
        {
            // (Its PC may not know yet that it's over.)
            _p.serve_t = 0;
            _p.parry_t = 0;
            _p.blind_t = min(_p.blind_t, SNOW_SLIDE);
            return;
        }
        // What is heard of it, as on one PC. (A jump: up all of a sudden.)
        if (!_p.ground && _p.vy < 0 && (_was_ground || _p.vy < _was_vy - 4))
        {
            sound("jump");
            puff(_p.net_x, _p.net_y + 12, 5, c_white, 1.6);
        }
        if (_p.serve_t > 0 && _was_serve == 0) xmas_sfx("scrape");
        if (_p.parry_t > 0 && _was_parry == 0) sound("guard");
    };

    // ---------- The snowballs ----------
    // The ones here also have: no (its number), wait (steps in the basket, waiting for the other PC's word), and
    // off_x and off_y (drawn this far from where it is: one moved on for late news doesn't jump there).

    snow_launch = launch;
    launch = function(_p, _x, _y, _vx, _vy, _served)
    {
        // (Rounded, so both PCs have exactly the same numbers.)
        var _r = function(_v) { return round(_v * 1000) / 1000; };
        var _e = { k: "ball", i: ++ball_no, x: _r(_x), y: _r(_y), vx: _r(_vx), vy: _r(_vy), s: _served, at: round(play_t) - 1 };
        put_ball(_p, _e);
        send(_e);
    };

    /// Snake _p's snowball, as event _e has it.
    static put_ball = function(_p, _e)
    {
        snow_launch(_p, _e.x, _e.y, _e.vx, _e.vy, _e.s);
        var _b = array_last(balls);
        _b.at = _e.at;
        _b.no = _e.i;
        _b.wait = 0;
        _b.off_x = 0;
        _b.off_y = 0;
        return _b;
    };

    /// Takes this snake's snowball number _no away.
    static remove_ball = function(_no)
    {
        for (var _i = array_length(balls) - 1; _i >= 0; _i--) if (balls[_i].pid == me && balls[_i].no == _no) array_delete(balls, _i, 1);
    };

    snow_fly = fly;
    fly = function(_b)
    {
        if (_b.wait == 0) return snow_fly(_b);
        var _m = rigs[1 - _b.pid];
        _b.x = _m.x;
        _b.y = _m.y + 14;
        return ++_b.wait > XSNOW_WAIT;
    };

    // (What this snake serves meets the other one on the other PC.)
    snow_touches = touches;
    touches = function(_b, _to) { return _b.pid != me && snow_touches(_b, _to); };

    snow_struck = struck;
    struck = function(_p, _b, _blinds)
    {
        send({ k: "hit", i: _b.no, x: round(_b.x), y: round(_b.y), b: _blinds });
        snow_struck(_p, _b, _blinds);
    };

    snow_block = block;
    block = function(_p, _b)
    {
        send({ k: "block", i: _b.no, x: round(_b.x), y: round(_b.y) });
        snow_block(_p, _b);
    };

    caught = function(_b, _p, _m)
    {
        if (_b.pid == me) { _b.wait = 1; return false; }
        // (Full already, and the host is about to say so.)
        if (_m.n >= SNOW_FILL) return true;
        send({ k: "in", i: _b.no, c: _m.n + 1 });
        score_ball(_p, _m);
        return true;
    };

    snow_full = full;
    full = function(_p, _m)
    {
        if (!is_host || winner >= 0) return;
        send({ k: "full", w: _p.pid });
        snow_full(_p, _m);
    };

    /// An event from the other PC.
    static heard = function(_e)
    {
        var _p = snakes[1 - me];
        switch (_e.k)
        {
            case "ball":
                if (winner >= 0) break;
                if (_e.s)
                {
                    puff(_e.x, _e.y, 10, c_white, 2.4);
                    sound("whip");
                    if (point_distance(0, 0, _e.vx, _e.vy) > 10) sound("snap");
                }
                // On to where it is by now.
                var _b = put_ball(_p, _e), _landed = false;
                repeat (clamp(round(play_t) - _e.at, 0, XSNOW_CATCH_UP)) if (!_landed) _landed = fly(_b);
                if (_landed) { var _at = array_get_index(balls, _b); if (_at >= 0) array_delete(balls, _at, 1); }
                _b.off_x = _e.x - _b.x;
                _b.off_y = _e.y - _b.y;
                break;
            case "hit":
                remove_ball(_e.i);
                if (winner < 0) snow_struck(_p, { pid: me, x: _e.x, y: _e.y }, _e.b);
                break;
            case "block":
                remove_ball(_e.i);
                if (winner < 0) snow_block(_p, _e);
                break;
            case "in":
                remove_ball(_e.i);
                var _m = rigs[1 - me];
                if (winner >= 0) { _m.n = _e.c; break; }
                _m.n = _e.c - 1;
                score_ball(snakes[me], _m);
                break;
            case "full":        // (from the host)
                if (winner < 0) snow_full(snakes[_e.w], rigs[1 - _e.w]);
                break;
        }
    };

    // ---------- Drawing ----------

    snow_draw_ball = draw_ball;
    draw_ball = function(_b)
    {
        var _x = _b.x, _y = _b.y;
        _b.x += _b.off_x;
        _b.y += _b.off_y;
        snow_draw_ball(_b);
        _b.x = _x;
        _b.y = _y;
    };

    snow_draw_note = draw_note;
    draw_note = function(_p)
    {
        // (What is dark, to be read on the snow, is light here: the friend's snow isn't on this screen.)
        if (_p.pid != me && colour_get_value(_p.note_col) < 200) _p.note_col = make_colour_rgb(190, 230, 255);
        snow_draw_note(_p);
    };

    draw_paused = function() { xmas_event_net_draw_paused(snakes[1 - me].who); };
    draw_results_keys = function(_again, _back) { xmas_event_net_draw_keys(_again, _back); };
}
