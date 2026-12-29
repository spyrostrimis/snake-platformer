/// DOWNHILL HISS ONLINE: the snowboard race (scr_xmas_race) on two PCs, over the game's own online link (see
/// "Online game" in obj_game's Create, and scr_net). The host is player 1, its friend player 2.
///
/// HissRaceOnline is the ordinary race (HissRace), with some of its functions put in the place of the ordinary
/// ones, so the slope and the rules are in scr_xmas_race only. Each PC shows its own snake, on the whole screen:
///  - both build the same slope, from the same seed;
///  - each PC moves its own snake, so its keys answer at once, and decides what the slope, a snowball, a
///    blizzard or thrown snow does to it, where its player sees it;
///  - about 30 times a second it says where its snake is. The other PC moves it on in between, and by as much as
///    the news was late, so both players see the same one in front;
///  - the host decides who bumps into whom, and who won: by each snake's own time, from its own GO.
/// What happens once goes as the game's own numbered events, all { t: "xw", k: what } (see "The Hiss-mas Games
/// online" in scr_xmas_net). Snowballs, blizzards and thrown snow are made on both PCs, from such an event.
///
/// Changing scr_xmas_race: another slope, speeds and times work online by themselves. Something new that one snake
/// does to the other needs its part here. In both cases raise NET_VERSION (scr_net) and XRACE_VERSION together,
/// as both copies must have the same slopes.
#macro XRACE_VERSION 23         // the oldest NET_VERSION that can play it
#macro XRACE_LATE 12            // the most steps a snake is moved on for news that was late
#macro XRACE_VIEW_W 800         // what the whole screen shows of the slope
#macro XRACE_NEAR 380           // the friend's snake is heard this far away

/// True if the friend's copy of the game doesn't know this race (or has other slopes).
function xmas_race_net_old() { return obj_game.net.peer_version < XRACE_VERSION; }

/// The host starts a race: from the room (_learn: first both see how it's played), or another one.
function xmas_race_net_begin(_learn = false)
{
    with (obj_game)
    {
        if (xmas_race_net_old()) { play_sfx(sfx.wrong); return; }
        xmas.event_serial++;
        var _seed = irandom(1000000);
        net_event({ t: "xw", k: "race", n: xmas.event_serial, c: character, s: _seed, h: _learn });
        xmas_race_net_open(character, _seed, xmas.event_serial, _learn);
    }
}

/// Both PCs: the race begins. _first: the host's snake.
function xmas_race_net_open(_first, _seed, _serial, _learn)
{
    with (obj_game)
    {
        xmas_event_net_carry_on();
        xmas_race_free();
        xmas.race = new HissRaceOnline(_first, _seed, _serial);
        if (_learn) xmas.race.howto = xmas_race_howto(_first, my_pid);
        state = "xrace";
        stop_music();       // (its song comes at GO: see step_song)
    }
}

/// One step of an online race: playing, paused or on its results.
function xmas_race_net_step(_menu, _pause)
{
    with (obj_game)
    {
        var _r = xmas.race;
        if (xmas_howto_net_step(_r, _menu)) return;
        if (xmas_event_net_paused(_r, _menu, _pause)) return;
        _r.step_song();
        if (_r.phase != "over")
        {
            if (_pause) net_pause(true); else _r.step();
            return;
        }
        _r.over_t++;
        _r.after();
        // (Not straight away: Enter's helpers, Space and A, are Jump too.)
        if (_r.over_t <= 70) return;
        if (_menu.back) xmas_event_net_leave(_r);
        else if (_menu.ok && net_mode == "host") { play_sfx(sfx.select); xmas_race_net_begin(); }
    }
}

/// A race on two PCs. _serial: its number (the rest as for HissRace; _first is the host's snake).
/// The race_... are HissRace's own functions, for use in those that take their place.
function HissRaceOnline(_first, _seed, _serial) : HissRace(_first, _seed) constructor
{
    serial = _serial;
    is_host = obj_game.net_mode == "host";
    me = obj_game.my_pid;       // this PC's snake
    peer_tick = -1;             // the newest packet read
    view_w = XRACE_VIEW_W;
    tags = true;
    var _peer = riders[1 - me];
    _peer.net_x = _peer.x;      // where the other PC says its snake is, moved on
    _peer.net_y = _peer.y;
    _peer.net_ang = 0;
    _peer.net_t = 0;            // steps since it did

    static airs = ["", "hop", "ramp"];

    /// How many steps ago the other PC sent what comes in now.
    static late = function() { return clamp(round(obj_game.net.ping_ms * 0.03), 0, XRACE_LATE); };

    // (The friend hears of the race a little later: this way GO comes at the same moment.)
    if (!is_host) t = late();

    // More trees and lamps further out, as the view is wider here. (Only to look at.)
    var _scene = [spr_xmas_pine, spr_xmas_tree, spr_xmas_pine, spr_xmas_lamp, spr_xmas_pine, spr_xmas_gifts, spr_xmas_pine, spr_xmas_snowman];
    for (var _s = -1; _s <= 1; _s += 2) for (var _y = 40; _y < RACE_LEN + 700; _y += random_range(34, 62))
    {
        var _o = put("edge", _s * random_range(290, 470), _y, _s);
        _o.spr = _scene[irandom(array_length(_scene) - 1)];
    }
    for (var _i = 0; _i < array_length(rows); _i++) array_sort(rows[_i], function(_a, _b) { return sign(_a.y - _b.y); });

    /// Tells the other PC event _e.
    static send = function(_e) { _e.t = "xw"; _e.n = serial; obj_game.net_event(_e); };

    // ---------- The snakes ----------

    controls = function(_p) { return read_controls(0, 1); };
    key_set = function(_p) { return "p1"; };
    label = function(_pid) { return (_pid == me) ? "YOU" : "FRIEND"; };

    // (Down, both snakes celebrate on each PC by themselves: nothing more is sent of them.)
    heard_near = function(_p) { return phase == "go" && (_p.pid == me || abs(_p.y - riders[me].y) < XRACE_NEAR); };

    race_move = move;
    move = function(_p)
    {
        if (_p.pid != me) { if (_p.time >= 0) celebrate(_p); else move_peer(_p); return; }
        var _racing = _p.time < 0;
        race_move(_p);
        if (!_racing || _p.time < 0) return;
        send({ k: "down", s: _p.time });
        // (Side by side at the finish: only the times tell who was first.)
        var _other = riders[1 - me];
        if (_other.time < 0 && _other.y > RACE_LEN - 120) tell(_p, "A CLOSE ONE!", make_colour_rgb(255, 230, 120), 160);
    };

    /// The other PC's snake, on its way to where it was last seen going.
    static move_peer = function(_p)
    {
        static _counts = ["crash_t", "safe_t", "boost_t", "slow_t", "dig_t", "hit_t", "trick_t"];
        for (var _i = 0; _i < array_length(_counts); _i++) if (_p[$ _counts[_i]] > 0) _p[$ _counts[_i]]--;
        if (++_p.net_t < 20) move_on(_p, true);
        // (What it was wrong about, it makes good little by little.)
        var _far = point_distance(_p.x, _p.y, _p.net_x, _p.net_y) > 260;
        _p.x = lerp(_p.x, _p.net_x, _far ? 1 : 0.2);
        _p.y = lerp(_p.y, _p.net_y, _far ? 1 : 0.2);
        _p.ang = lerp(_p.ang, _p.net_ang, 0.5);
        array_insert(_p.angs, 0, _p.ang);
        array_pop(_p.angs);
        if (_p.crash_t == 0) wake(_p);
    };

    /// One step on for the other snake as it was going. _shown: also where it's drawn.
    static move_on = function(_p, _shown)
    {
        if (_p.crash_t > 0) return;
        var _vx = dsin(_p.net_ang) * _p.v + _p.kick, _vy = dcos(_p.net_ang) * _p.v;
        _p.kick *= 0.9;
        _p.net_x = clamp(_p.net_x + _vx, -RACE_EDGE, RACE_EDGE);
        _p.net_y += _vy;
        if (_shown) { _p.x = clamp(_p.x + _vx, -RACE_EDGE, RACE_EDGE); _p.y += _vy; }
        if (_p.air == "") return;
        _p.z += _p.vz;
        _p.vz -= (_p.air == "ramp") ? 0.17 : 0.22;
        if (_p.z <= 0 && _p.vz < 0) { _p.z = 0; _p.vz = 0; _p.air = ""; }
    };

    static write = function(_b)
    {
        var _p = riders[me];
        buffer_write(_b, buffer_f32, _p.x);
        buffer_write(_b, buffer_f32, _p.y);
        buffer_write(_b, buffer_f32, _p.z);
        buffer_write(_b, buffer_f32, _p.ang);
        buffer_write(_b, buffer_f32, _p.v);
        buffer_write(_b, buffer_f32, _p.vz);
        buffer_write(_b, buffer_f32, _p.kick);
        buffer_write(_b, buffer_s8, _p.face);
        buffer_write(_b, buffer_u8, array_get_index(airs, _p.air));
        buffer_write(_b, buffer_u8, _p.tuck ? 1 : 0);
        buffer_write(_b, buffer_u8, _p.crash_t);
        buffer_write(_b, buffer_u8, _p.safe_t);
        buffer_write(_b, buffer_u8, _p.boost_t);
        buffer_write(_b, buffer_u8, _p.slow_t);
        buffer_write(_b, buffer_u8, _p.dig_t);
        buffer_write(_b, buffer_u8, _p.hit_t);
        buffer_write(_b, buffer_u8, _p.trick_t);
    };

    static read = function(_b)
    {
        var _p = riders[1 - me], _was = _p.crash_t, _air = _p.air;
        if (_p.time >= 0) return;
        _p.net_x = buffer_read(_b, buffer_f32);
        _p.net_y = buffer_read(_b, buffer_f32);
        _p.z = buffer_read(_b, buffer_f32);
        _p.net_ang = buffer_read(_b, buffer_f32);
        _p.v = buffer_read(_b, buffer_f32);
        _p.vz = buffer_read(_b, buffer_f32);
        _p.kick = buffer_read(_b, buffer_f32);
        _p.face = buffer_read(_b, buffer_s8);
        _p.air = airs[buffer_read(_b, buffer_u8)];
        _p.tuck = buffer_read(_b, buffer_u8) == 1;
        _p.crash_t = buffer_read(_b, buffer_u8);
        _p.safe_t = buffer_read(_b, buffer_u8);
        _p.boost_t = buffer_read(_b, buffer_u8);
        _p.slow_t = buffer_read(_b, buffer_u8);
        _p.dig_t = buffer_read(_b, buffer_u8);
        _p.hit_t = buffer_read(_b, buffer_u8);
        _p.trick_t = buffer_read(_b, buffer_u8);
        _p.net_t = 0;
        // What is heard and seen of it, as on one PC.
        var _near = abs(_p.net_y - riders[me].y) < XRACE_NEAR;
        if (_p.crash_t > _was + 20)
        {
            puff(_p.net_x, _p.net_y, 26, c_white, 3.6);
            if (_near) { sound("smash"); sound("bonk"); }
        }
        else if (_air == "" && _p.air != "" && _p.vz > 2 && _near) sound((_p.air == "hop") ? "jump" : "spring");
        if (phase == "go") repeat (late()) move_on(_p, false);
    };

    // ---------- What the snakes do to each other ----------

    // Each PC decides it for its own snake: what the other one feels comes with its news.
    race_crash = crash;
    crash = function(_p, _time = 50, _text = "OUCH!") { if (_p.pid == me) race_crash(_p, _time, _text); };

    race_freeze = freeze;
    freeze = function(_p) { if (_p.pid == me) race_freeze(_p); };

    race_blind = blind;
    blind = function(_p)
    {
        if (_p.pid != me) return;
        send({ k: "eye" });
        race_blind(_p);
    };

    // (Only this PC's snake gets to these: the other one's come from there.)
    race_throw_ball = throw_ball;
    throw_ball = function(_p, _far) { send({ k: "ball", f: _far }); race_throw_ball(_p, _far); };

    race_send_storm = send_storm;
    send_storm = function(_p, _dir) { send({ k: "storm", d: _dir }); race_send_storm(_p, _dir); };

    race_throw_snow = throw_snow;
    throw_snow = function(_p) { send({ k: "snow" }); race_throw_snow(_p); };

    race_break_man = break_man;
    break_man = function(_o) { send({ k: "man", x: round(_o.x), y: round(_o.y) }); race_break_man(_o); };

    race_cut_tape = cut_tape;
    cut_tape = function(_o, _at) { send({ k: "tape", x: round(_o.x), y: round(_o.y), a: _at }); race_cut_tape(_o, _at); };

    // The host decides who bumped into whom.
    race_meet = meet;
    meet = function() { if (is_host) race_meet(); };

    race_bounce = bounce;
    bounce = function(_s, _x, _y) { send({ k: "bounce", s: _s, x: round(_x), y: round(_y) }); race_bounce(_s, _x, _y); };

    race_knock = knock;
    knock = function(_who, _away, _dir, _push, _x, _y)
    {
        send({ k: "knock", w: _who, a: _away, d: _dir, p: _push, x: round(_x), y: round(_y) });
        race_knock(_who, _away, _dir, _push, _x, _y);
    };

    // The host decides when it's over, and with which times.
    race_finish = finish;
    finish = function()
    {
        if (!is_host) return;
        send({ k: "over", a: riders[0].time, b: riders[1].time });
        race_finish();
    };

    /// An event from the other PC.
    static heard = function(_e)
    {
        var _p = riders[1 - me], _mine = riders[me];
        if (phase == "over") return;
        switch (_e.k)
        {
            case "down":
                _p.time = _e.s;
                if (_mine.time < 0) tell(_mine, "YOUR FRIEND HAS FINISHED!", make_colour_rgb(255, 170, 120), 90);
                break;
            case "ball": race_throw_ball(_p, _e.f); break;
            case "storm": race_send_storm(_p, _e.d); break;
            case "snow": race_throw_snow(_p); xmas_sfx("scrape"); break;
            case "eye": tell(_mine, "BULLSEYE!", make_colour_rgb(160, 255, 140), 60); sound("splash"); break;
            case "man":
                var _row = rows[clamp(_e.y div RACE_ROW, 0, array_length(rows) - 1)];
                for (var _i = 0; _i < array_length(_row); _i++)
                    if (_row[_i].kind == "snowman" && abs(_row[_i].x - _e.x) < 2 && abs(_row[_i].y - _e.y) < 2) race_break_man(_row[_i]);
                break;

            case "tape":
                var _row = rows[clamp(_e.y div RACE_ROW, 0, array_length(rows) - 1)];
                for (var _i = 0; _i < array_length(_row); _i++)
                    if (_row[_i].kind == "tape" && _row[_i].hit_t == 0 && abs(_row[_i].x - _e.x) < 2 && abs(_row[_i].y - _e.y) < 2) race_cut_tape(_row[_i], _e.a);
                break;

            // ----- from the host -----
            case "bounce": race_bounce(_e.s, _e.x, _e.y); break;
            case "knock":
                // (Off its board by now, or down: nothing more happens to it.)
                if (_e.w != me && (_mine.crash_t > 0 || _mine.time >= 0)) break;
                race_knock(_e.w, _e.a, _e.d, _e.p, _e.x, _e.y);
                break;
            case "over":
                riders[0].time = _e.a;
                riders[1].time = _e.b;
                race_finish();
                break;
        }
    };

    // ---------- Drawing ----------

    draw = function()
    {
        draw_view(me, 0);
        if (phase == "over") { draw_over(); return; }
        if (!paused) draw_hud(riders[me], 0, 640, true);
        draw_middle(612);
        if (paused) draw_paused();
    };

    draw_paused = function() { xmas_event_net_draw_paused(riders[1 - me].who); };
    draw_results_keys = function(_again, _back) { xmas_event_net_draw_keys(_again, _back); };
}
