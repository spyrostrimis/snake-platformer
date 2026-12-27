/// GODS REST YE MERRY ONLINE: the temple heist (scr_xmas_gods) on two PCs, over the game's own online link (see
/// "Online game" in obj_game's Create, and scr_net). The host is player 1, on the left, its friend player 2.
///
/// HissGodsOnline is the ordinary heist (HissGods), with some of its functions put in the place of the ordinary
/// ones, so the rules are in scr_xmas_gods only. Both PCs show the same screen. Who does what:
///  - each PC runs its own side of the column: its snake, its platforms (where they come is up to that PC), the
///    diamonds and treats on them, the vines, and the magic that is after its snake. So for each player everything
///    its snake touches is right there, with nothing late. About 30 times a second it tells the other PC how it all is;
///  - the host runs the column: how high the heads are, the turns, who sleeps, who is angry, and whose turn it is to
///    breathe or let loose. The friend's PC follows (see read_column);
///  - whether a tongue hit a god that sleeps is up to the PC of that snake: what its player saw counts. The friend's
///    PC turns the column at once, and then waits until the host has heard of it (claims). If both hit one at the same
///    moment both get their diamond, and the column turns the host's way;
///  - magic that is parried changes hands: from then on the other PC decides whom it hits;
///  - the host says who won: if both trees are full at the same moment, the one it heard of first counts.
/// What must not get lost goes as the game's own numbered events, all { t: "xw", k: what } (see "The Hiss-mas
/// Games online" in scr_xmas_net).
///
/// Changing scr_xmas_gods: other numbers work online by themselves. Something new that one snake does to the other, or
/// that is on one side of the column, needs its part here. In both cases raise NET_VERSION (scr_net) and XGODS_VERSION
/// together, as both PCs must have the same rules.
#macro XGODS_VERSION 9          // the oldest NET_VERSION that can play it
#macro XGODS_LATE 12            // the most steps the clock counts for a slow connection
#macro XGODS_SKIP 4             // so many steps a clock here may be off before it's put right
#macro XGODS_STATES ["awake", "yawn", "sleep", "hit"]
#macro XGODS_KINDS ["plain", "glide", "lift", "crack"]
#macro XGODS_THINGS ["gem", "pepper", "cookie"]
#macro XGODS_MOVES ["fly", "rest", "fall", "tongue"]

/// True if the friend's copy of the game doesn't know this heist (or has other rules).
function xmas_gods_net_old() { return obj_game.net.peer_version < XGODS_VERSION; }

/// The host starts a heist: from the room, or a rematch.
function xmas_gods_net_begin()
{
    with (obj_game)
    {
        if (xmas_gods_net_old()) { play_sfx(sfx.wrong); return; }
        xmas.event_serial++;
        net_event({ t: "xw", k: "heist", n: xmas.event_serial, c: character });
        xmas_gods_net_open(character, xmas.event_serial);
    }
}

/// Both PCs: the heist begins. _first: the host's snake.
function xmas_gods_net_open(_first, _serial)
{
    with (obj_game)
    {
        xmas_event_net_carry_on();
        xmas.heist = new HissGodsOnline(_first, _serial);
        state = "xgods";
        xmas_games_music(1.04);
    }
}

/// One step of an online heist: playing, paused or on its results.
function xmas_gods_net_step(_menu, _pause)
{
    with (obj_game)
    {
        var _h = xmas.heist;
        if (xmas_event_net_paused(_h, _menu, _pause)) return;
        if (_h.phase != "over")
        {
            if (_pause) net_pause(true); else _h.step();
            return;
        }
        _h.over_t++;
        _h.move_bits();
        // (Not straight away: Enter's helpers, Space and A, are Jump too.)
        if (_h.over_t <= 70) return;
        if (_menu.back) xmas_event_net_leave(_h);
        else if (_menu.ok && net_mode == "host") { play_sfx(sfx.select); xmas_gods_net_begin(); }
    }
}

/// A heist on two PCs. _serial: its number (_first is the host's snake).
/// The gods_... are HissGods's own functions, for use in those that take their place.
function HissGodsOnline(_first, _serial) : HissGods(_first) constructor
{
    serial = _serial;
    is_host = obj_game.net_mode == "host";
    me = obj_game.my_pid;       // this PC's snake, and its side
    peer_tick = -1;             // the newest packet read
    made = 0;                   // counts what this PC makes: the platforms, things and magic have numbers (no)
    claims = 0;                 // how often this snake's tongue met a god...
    claims_heard = 0;           // ... and the other one's, as far as this PC knows
    treat = "";                 // the mushroom or cookie that is due on this side
    ledge.no = 0;
    var _peer = snakes[1 - me];
    _peer.net_x = _peer.x;      // where the other PC says its snake is, moved on
    _peer.net_y = _peer.y;
    _peer.net_t = 0;            // steps since it did

    /// How many steps ago the other PC sent what comes in now.
    static late = function() { return clamp(round(obj_game.net.ping_ms * 0.03), 0, XGODS_LATE); };

    // (The friend hears of the heist a little later: this way GO comes at the same moment.)
    if (!is_host) t = late();

    /// Tells the other PC event _e. (Its t, k and n are taken.)
    static send = function(_e) { _e.t = "xw"; _e.n = serial; obj_game.net_event(_e); };

    /// The number of a platform or thing on this side.
    static number = function(_o)
    {
        if (!variable_struct_exists(_o, "no")) _o.no = ++made;
        return _o.no;
    };

    /// The other side's platform or thing number _no in _all; undefined if there's none.
    static peer_find = function(_all, _no)
    {
        for (var _i = 0; _i < array_length(_all); _i++) if (_all[_i].pid != me && _all[_i].no == _no) return _all[_i];
        return undefined;
    };

    controls = function(_p) { return read_controls(0, 1); };
    key_set = function(_p) { return "p1"; };
    label = function(_pid) { return (_pid == me) ? "YOU" : "FRIEND"; };

    // (What a snake says comes with the rest of it.)
    gods_tell = tell;
    tell = function(_p, _text, _col = c_white, _time = 60) { if (_p.pid == me) gods_tell(_p, _text, _col, _time); };

    // ---------- The column ----------

    gods_step_gods = step_gods;
    step_gods = function()
    {
        if (is_host) { gods_step_gods(); return; }
        // The friend: only what goes on by itself. The rest comes from the host.
        if (play_t < GODS_QUAKE) return;
        ride += ride_pace();
        head_y = lerp(GODS_LOW, GODS_HIGH, 0.5 - 0.5 * dcos(ride));
        if (turn_t > 0)
        {
            if (++turn_t > GODS_TURN)
            {
                turn_t = 0;
                quarter = (quarter + turn_dir + 4) mod 4;
                sound("bonk");
            }
        }
        else if (turn_wait > 1 && --turn_wait == GODS_GRIND) sound("rattle");
        for (var _i = 0; _i < 4; _i++)
        {
            var _g = gods[_i];
            if (_g.shield > 0) _g.shield--;
            if (_g.t > 1) _g.t--;
            if (_g.cast > 0) _g.cast = min(_g.cast + 1, GODS_CAST_WARN);
            if (_g.state == "sleep" && _g.t == GODS_STIR && (_i == god_of(0) || _i == god_of(1))) sound("chat");
        }
    };

    gods_poke = poke;
    poke = function(_p)
    {
        if (_p.poked) return;
        var _k = god_of(_p.pid), _hit = asleep(gods[_k]);
        gods_poke(_p);
        if (!_p.poked) return;
        claims++;
        send({ k: "poke", g: _k, h: _hit });
    };

    static write_column = function(_b)
    {
        buffer_write(_b, buffer_u8, claims_heard & 255);
        buffer_write(_b, buffer_f32, ride mod 360);
        buffer_write(_b, buffer_u8, quarter);
        buffer_write(_b, buffer_s8, turn_dir);
        buffer_write(_b, buffer_u8, turn_t);
        buffer_write(_b, buffer_u16, max(0, turn_wait));
        for (var _i = 0; _i < 4; _i++)
        {
            var _g = gods[_i];
            buffer_write(_b, buffer_u8, array_get_index(XGODS_STATES, _g.state));
            buffer_write(_b, buffer_u16, clamp(_g.t, 0, 65535));
            buffer_write(_b, buffer_u8, _g.cast);
            buffer_write(_b, buffer_u8, _g.anger);
        }
        var _w = wrath ?? { god: 255, pid: 0, t: 0 };
        buffer_write(_b, buffer_u8, _w.god);
        buffer_write(_b, buffer_u8, _w.pid);
        buffer_write(_b, buffer_u8, min(_w.t, 255));
    };

    /// The friend: how the host's column is. What's here already goes on as it is, if it's nearly the same, so nothing jerks.
    static read_column = function(_b)
    {
        // (While the host hasn't heard of this snake's last hit, its column is older than the one here. All must be read anyway.)
        var _new = buffer_read(_b, buffer_u8) == (claims & 255) && phase == "go" && winner < 0 && play_t >= GODS_QUAKE;
        var _ride = buffer_read(_b, buffer_f32), _quarter = buffer_read(_b, buffer_u8), _dir = buffer_read(_b, buffer_s8), _turn = buffer_read(_b, buffer_u8), _wait = buffer_read(_b, buffer_u16);
        if (_new)
        {
            var _off = angle_difference(_ride + late() * ride_pace(), ride);
            ride += (abs(_off) > 12) ? _off : clamp(_off, -0.4, 0.4);

            // Where the column will rest, there and here.
            var _there = (_turn > 0) ? (_quarter + _dir + 4) mod 4 : _quarter, _here = (turn_t > 0) ? (quarter + turn_dir + 4) mod 4 : quarter;
            if (_there != _here || (_turn > 0 && turn_t > 0 && abs(_turn - turn_t) > 14))
            {
                if (_turn > 0 && turn_t == 0) { sound("rebound"); sound("charge"); }
                quarter = _quarter;
                turn_dir = _dir;
                turn_t = _turn;
            }
            if (_turn == 0 && abs(_wait - turn_wait) > XGODS_SKIP) turn_wait = _wait;
            if (_turn > 0) turn_wait = GODS_TURN_EVERY;
        }
        for (var _i = 0; _i < 4; _i++)
        {
            var _state = XGODS_STATES[buffer_read(_b, buffer_u8)], _t = buffer_read(_b, buffer_u16), _cast = buffer_read(_b, buffer_u8), _anger = buffer_read(_b, buffer_u8), _g = gods[_i];
            if (!_new) continue;
            if (_state != _g.state || abs(_t - _g.t) > XGODS_SKIP) _g.t = _t;
            _g.state = _state;
            if (_cast > 0 && _g.cast == 0) sound("charge");
            if (_cast == 0 || _g.cast == 0) _g.cast = _cast;
            if (_anger >= GODS_ANGRY && _g.anger < GODS_ANGRY) sound("growl");
            _g.anger = _anger;
        }
        var _god = buffer_read(_b, buffer_u8), _pid = buffer_read(_b, buffer_u8), _wt = buffer_read(_b, buffer_u8);
        if (!_new) return;
        if (_god == 255) wrath = undefined;
        else if (is_undefined(wrath) && _wt < GODS_WRATH + 20)
        {
            wrath = { god: _god, pid: _pid, t: _wt };
            shake = max(shake, 24);
            sound("growl");
            sound("charge");
        }
    };

    // ---------- Magic ----------
    // What is after this snake is moved, and may hit, here. What is after the other one is only shown, until the other PC
    // says it's gone, or was sent back.

    gods_breathe = breathe;
    breathe = function(_pid, _god = god_of(_pid)) { if (_pid == me) gods_breathe(_pid, _god); else send({ k: "breathe", g: _god }); };

    gods_add_magic = add_magic;
    add_magic = function(_m)
    {
        // (Even or odd: no number is used on both PCs.)
        _m.no = ++made * 2 + me;
        gods_add_magic(_m);
        send({ k: "mag", i: _m.no, w: _m.kind, g: _m.god, x: _m.x, y: _m.y, vx: _m.vx, vy: _m.vy, z: _m.wait });
    };

    static remove_magic = function(_no)
    {
        for (var _i = array_length(magic) - 1; _i >= 0; _i--) if (magic[_i].no == _no) array_delete(magic, _i, 1);
    };

    gods_meets = meets;
    meets = function(_p, _m)
    {
        if (_p.pid != me) return false;
        if (gods_meets(_p, _m)) { send({ k: "gone", i: _m.no, x: _m.x, y: _m.y, b: _m.back && _p.blown_t == 0 }); return true; }
        // (Parried: it's the other one's now.)
        if (_m.pid != me) send({ k: "back", i: _m.no, w: _m.kind, g: _m.god, x: _m.x, y: _m.y, vx: _m.vx, vy: _m.vy });
        return false;
    };

    // (Magic that was sent back turns after its snake, so the other PC is told where it is: it would fly another way there.)
    static write_magic = function(_b)
    {
        var _all = [];
        for (var _i = 0; _i < array_length(magic); _i++) if (magic[_i].pid == me && magic[_i].back) array_push(_all, magic[_i]);
        buffer_write(_b, buffer_u8, array_length(_all));
        for (var _i = 0; _i < array_length(_all); _i++)
        {
            var _m = _all[_i];
            buffer_write(_b, buffer_u16, _m.no);
            buffer_write(_b, buffer_u8, _m.god);
            buffer_write(_b, buffer_f32, _m.x);
            buffer_write(_b, buffer_f32, _m.y);
            buffer_write(_b, buffer_f32, _m.vx);
            buffer_write(_b, buffer_f32, _m.vy);
        }
    };

    static read_magic = function(_b)
    {
        repeat (buffer_read(_b, buffer_u8))
        {
            var _no = buffer_read(_b, buffer_u16), _god = buffer_read(_b, buffer_u8), _x = buffer_read(_b, buffer_f32), _y = buffer_read(_b, buffer_f32), _vx = buffer_read(_b, buffer_f32), _vy = buffer_read(_b, buffer_f32);
            if (winner >= 0) continue;
            var _m = undefined;
            for (var _i = 0; _i < array_length(magic); _i++) if (magic[_i].no == _no) _m = magic[_i];
            if (is_undefined(_m))
            {
                _m = { no: _no, kind: "breath", god: _god, pid: 1 - me, x: _x, y: _y, vx: _vx, vy: _vy, age: 0, wait: 0, back: true };
                array_push(magic, _m);
            }
            _m.x = lerp(_m.x, _x, 0.4);
            _m.y = lerp(_m.y, _y, 0.4);
            _m.vx = _vx;
            _m.vy = _vy;
        }
    };

    gods_parry_block = parry_block;
    parry_block = function(_p, _x, _y)
    {
        if (_p.pid != me) return;
        if (_p.parry_flash == 0) send({ k: "block", x: _x, y: _y });
        gods_parry_block(_p, _x, _y);
    };

    gods_blow = blow;
    blow = function(_p, _god, _x, _y)
    {
        if (_p.pid != me) return;
        send({ k: "blow", g: _god, x: _x, y: _y });
        gods_blow(_p, _god, _x, _y);
    };

    // ---------- What a furious god does ----------

    // (The host says when, and the PC on whose side it happens makes the icicles, vines, fires and stars.)
    gods_unleash = unleash;
    unleash = function(_god, _pid)
    {
        if (!is_host) return;
        send({ k: "fury", g: _god, p: _pid });
        fury(_god, _pid);
    };

    static fury = function(_god, _pid)
    {
        if (_pid != me)
        {
            shake = 34;
            xmas_sfx("boom");
            if (_god == 0) ice_t[_pid] = GODS_ICE;
            if (_god == 3) dark_t[_pid] = GODS_DARK;
            return;
        }
        gods_unleash(_god, _pid);
        if (_god != 1) return;
        var _all = [];
        for (var _i = 0; _i < array_length(vines); _i++) if (vines[_i].pid == me) array_push(_all, [vines[_i].x, vines[_i].high, vines[_i].t]);
        send({ k: "vines", v: _all });
    };

    // ---------- The platforms ----------

    gods_grow = grow;
    grow = function(_pid) { if (_pid == me) gods_grow(_pid); };

    gods_step_plats = step_plats;
    step_plats = function()
    {
        // (Those on the other side fall when they do on the other PC.)
        for (var _i = 0; _i < array_length(plats); _i++) if (plats[_i].pid != me) plats[_i].age = min(plats[_i].age, plats[_i].life - 2);
        gods_step_plats();
    };

    gods_glide = glide;
    glide = function(_l)
    {
        var _p = snakes[_l.pid], _x = _p.x, _y = _p.y;
        gods_glide(_l);
        if (_l.pid == me) return;
        _p.net_x += _p.x - _x;
        _p.net_y += _p.y - _y;
    };

    static write_plats = function(_b)
    {
        var _all = [];
        for (var _i = 0; _i < array_length(plats); _i++) if (plats[_i].pid == me) array_push(_all, plats[_i]);
        buffer_write(_b, buffer_u8, array_length(_all));
        for (var _i = 0; _i < array_length(_all); _i++)
        {
            var _l = _all[_i];
            buffer_write(_b, buffer_u16, number(_l));
            buffer_write(_b, buffer_u8, array_get_index(XGODS_KINDS, _l.kind));
            buffer_write(_b, buffer_f32, _l.home_d);
            buffer_write(_b, buffer_f32, _l.home_y);
            buffer_write(_b, buffer_u8, _l.half);
            buffer_write(_b, buffer_f32, _l.sway);
            buffer_write(_b, buffer_f32, _l.pace);
            buffer_write(_b, buffer_u16, _l.age);
            buffer_write(_b, buffer_u16, _l.life);
            buffer_write(_b, buffer_u16, _l.fire);
        }
    };

    static read_plats = function(_b)
    {
        var _seen = {}, _n = buffer_read(_b, buffer_u8);
        repeat (_n)
        {
            var _no = buffer_read(_b, buffer_u16), _kind = XGODS_KINDS[buffer_read(_b, buffer_u8)], _d = buffer_read(_b, buffer_f32), _y = buffer_read(_b, buffer_f32);
            var _half = buffer_read(_b, buffer_u8), _sway = buffer_read(_b, buffer_f32), _pace = buffer_read(_b, buffer_f32);
            var _age = buffer_read(_b, buffer_u16), _life = buffer_read(_b, buffer_u16), _fire = buffer_read(_b, buffer_u16);
            // (At the end each PC lets them fall by itself.)
            if (winner >= 0) continue;
            _seen[$ string(_no)] = true;
            var _l = peer_find(plats, _no);
            if (is_undefined(_l))
            {
                _l = { no: _no, pid: 1 - me, kind: _kind, d: _d, y: _y, home_d: _d, home_y: _y, half: _half, sway: _sway, pace: _pace, age: _age, life: _life, fire: _fire };
                array_push(plats, _l);
            }
            if (abs(_age - _l.age) > XGODS_SKIP) _l.age = _age;
            _l.life = _life;
            if (_fire == 0 || abs(_fire - _l.fire) > XGODS_SKIP) _l.fire = _fire;
        }
        if (winner >= 0) return;
        for (var _i = array_length(plats) - 1; _i >= 0; _i--)
        {
            var _l = plats[_i];
            if (_l.pid == me || variable_struct_exists(_seen, string(_l.no))) continue;
            array_delete(plats, _i, 1);
            sound("rattle");
            plat_falls(_l);
        }
    };

    // ---------- Diamonds, mushrooms and cookies ----------

    // (The host says when a treat comes, and each PC finds a place for its own.)
    step_items = function()
    {
        if (is_host && play_t >= GODS_QUAKE && --item_t <= 0)
        {
            treat = item_next;
            send({ k: "treat", w: treat });
            item_next = (item_next == "pepper") ? "cookie" : "pepper";
            item_t = GODS_ITEM_EVERY;
        }
        if (treat == "") return;
        var _on = pick_plat(me, 330);
        if (is_undefined(_on)) return;
        put_item(me, treat, _on);
        sound("spring");
        treat = "";
    };

    gods_step_things = step_things;
    step_things = function()
    {
        if (winner >= 0) { gods_step_things(); return; }
        var _mine = [], _theirs = [];
        for (var _i = 0; _i < array_length(things); _i++) array_push((things[_i].pid == me) ? _mine : _theirs, things[_i]);
        things = _mine;
        gods_step_things();
        for (var _i = 0; _i < array_length(_theirs); _i++) { step_peer_thing(_theirs[_i]); array_push(things, _theirs[_i]); }
    };

    /// A thing on the other side goes on the way it was going. (What becomes of it comes from the other PC.)
    static step_peer_thing = function(_g)
    {
        _g.age++;
        switch (_g.state)
        {
            case "fly":
                var _q = min(1, _g.age / GODS_GEM_FLY);
                _g.x = lerp(_g.from_x, from_side(_g.pid, _g.on.d + _g.off), _q);
                _g.y = lerp(_g.from_y, _g.on.y - 10, _q) - 4 * 84 * _q * (1 - _q);
                if (_g.age mod 4 == 0) puff(_g.x, _g.y, 1, thing_colour(_g), 0.6);
                break;
            case "rest":
                _g.x = from_side(_g.pid, _g.on.d + _g.off);
                _g.y = _g.on.y - 10;
                break;
            case "fall":
                _g.vy = min(_g.vy + 0.32, 9);
                _g.y += _g.vy;
                break;
            case "tongue":
                var _p = snakes[_g.pid];
                _g.x = lerp(_g.x, mouth_x(_p), 0.3);
                _g.y = lerp(_g.y, _p.y + 6, 0.3);
                break;
        }
    };

    static write_things = function(_b)
    {
        var _all = [];
        for (var _i = 0; _i < array_length(things); _i++) if (things[_i].pid == me) array_push(_all, things[_i]);
        buffer_write(_b, buffer_u8, array_length(_all));
        for (var _i = 0; _i < array_length(_all); _i++)
        {
            var _g = _all[_i];
            buffer_write(_b, buffer_u16, number(_g));
            buffer_write(_b, buffer_u8, array_get_index(XGODS_THINGS, _g.kind));
            buffer_write(_b, buffer_u8, _g.god);
            buffer_write(_b, buffer_u8, array_get_index(XGODS_MOVES, _g.state));
            buffer_write(_b, buffer_u16, _g.age);
            buffer_write(_b, buffer_u16, _g.life);
            buffer_write(_b, buffer_u16, number(_g.on));
            buffer_write(_b, buffer_f32, _g.off);
            buffer_write(_b, buffer_f32, _g[$ "from_x"] ?? _g.x);
            buffer_write(_b, buffer_f32, _g[$ "from_y"] ?? _g.y);
            buffer_write(_b, buffer_f32, _g.x);
            buffer_write(_b, buffer_f32, _g.y);
            buffer_write(_b, buffer_f32, _g.vy);
        }
    };

    static read_things = function(_b)
    {
        var _seen = {}, _n = buffer_read(_b, buffer_u8);
        repeat (_n)
        {
            var _no = buffer_read(_b, buffer_u16), _kind = XGODS_THINGS[buffer_read(_b, buffer_u8)], _god = buffer_read(_b, buffer_u8), _state = XGODS_MOVES[buffer_read(_b, buffer_u8)];
            var _age = buffer_read(_b, buffer_u16), _life = buffer_read(_b, buffer_u16), _on_no = buffer_read(_b, buffer_u16), _off = buffer_read(_b, buffer_f32);
            var _fx = buffer_read(_b, buffer_f32), _fy = buffer_read(_b, buffer_f32), _x = buffer_read(_b, buffer_f32), _y = buffer_read(_b, buffer_f32), _vy = buffer_read(_b, buffer_f32);
            if (winner >= 0) continue;
            _seen[$ string(_no)] = true;
            var _g = peer_find(things, _no), _on = (_on_no == 0) ? ledge : peer_find(plats, _on_no);
            if (is_undefined(_g))
            {
                _g = { no: _no, pid: 1 - me, kind: _kind, god: _god, state: _state, age: _age, life: _life, on: _on ?? ledge, off: _off, from_x: _fx, from_y: _fy, x: _x, y: _y, vy: _vy, pull: 0 };
                array_push(things, _g);
                if (_kind != "gem") puff(_x, _y - 4, 14, thing_colour(_g), 2.4);
            }
            if (!is_undefined(_on)) _g.on = _on;
            if (_state != _g.state)
            {
                if (_g.state == "fly" && _state == "rest") { sound("select"); puff(_x, _y + 8, 6, thing_colour(_g), 1.8); }
                if (_state == "tongue") sound("slurp");
                _g.state = _state;
                _g.age = _age;
                _g.x = _x;
                _g.y = _y;
                _g.vy = _vy;
            }
            if (abs(_age - _g.age) > XGODS_SKIP) _g.age = _age;
        }
        if (winner >= 0) return;
        for (var _i = array_length(things) - 1; _i >= 0; _i--)
        {
            var _g = things[_i];
            if (_g.pid == me || variable_struct_exists(_seen, string(_g.no))) continue;
            array_delete(things, _i, 1);
            // It broke, was lost in the chasm, was taken, or its time was up.
            if (_g.state == "fall")
            {
                if (_g.y > GODS_H - 10) continue;
                puff(_g.x, _g.y + 6, 20, thing_colour(_g), 3.2);
                if (_g.kind == "gem") xmas_sfx("glass"); else sound("squelch");
                continue;
            }
            puff(_g.x, _g.y, 13, thing_colour(_g), 2.4);
            if (_g.state == "rest" && _g.age > _g.life - 12) sound("pop");
        }
    };

    gods_deliver = deliver;
    deliver = function(_p)
    {
        var _n = array_length(_p.gems);
        gods_deliver(_p);
        if (array_length(_p.gems) > _n) send({ k: "home", g: _p.gems[_n] });
    };

    gods_won = won;
    won = function(_p)
    {
        // (The friend waits for the host's word.)
        if (!is_host || winner >= 0) return;
        send({ k: "won", w: _p.pid });
        gods_won(_p);
    };

    // ---------- The snakes ----------

    gods_falls = falls;
    falls = function(_p)
    {
        send({ k: "fell", x: _p.x, s: _p.sack });
        gods_falls(_p);
    };

    gods_move = move;
    move = function(_p) { if (_p.pid == me) gods_move(_p); else move_peer(_p); };

    /// The other PC's snake, on its way to where it was last seen going.
    static move_peer = function(_p)
    {
        if (_p.note_t > 0) _p.note_t--;
        if (_p.gone) return;
        if (_p.blink > 0) _p.blink--; else if (irandom(180) == 0) _p.blink = 8;
        if (_p.safe_t > 0) _p.safe_t--;
        if (_p.blown_t > 0) _p.blown_t--;
        if (_p.long_t > 0) _p.long_t--;
        if (_p.high_t > 0) _p.high_t--;
        if (_p.parry_safe > 0) _p.parry_safe--;
        if (_p.parry_flash > 0) _p.parry_flash--;
        if (_p.parry_t > 0) _p.parry_t = min(_p.parry_t + 1, PARRY_WIND + PARRY_TIME);
        if (_p.out_t > 0)
        {
            _p.out_t = max(1, _p.out_t - 1);
            if (_p.out_t mod 3 == 0) puff(_p.x, _p.y, 2, make_colour_rgb(190, 230, 255), 1.2);
        }
        else if (++_p.net_t < 10 && _p.parry_t == 0)
        {
            _p.net_x = from_side(_p.pid, clamp(from_side(_p.pid, _p.net_x + _p.vx), 12, GODS_NEAR));
            if (!_p.ground)
            {
                var _feet = _p.net_y + 12;
                _p.vy = min(_p.vy + (_p.lift ? SNOW_LIFT : 0.45), 9);
                _p.net_y = max(18, _p.net_y + _p.vy);
                var _on = (_p.vy >= 0) ? landing(_p.pid, _p.net_x, 9, _feet, _p.net_y + 12) : undefined;
                if (!is_undefined(_on)) { _p.net_y = _on.y - 12; _p.vy = 0; }
            }
        }
        _p.x = lerp(_p.x, _p.net_x, 0.5);
        _p.y = lerp(_p.y, _p.net_y, 0.5);
        body(_p);
    };

    static write_snake = function(_b)
    {
        // (On a platform its x is told from the platform's middle: that moves too.)
        var _p = snakes[me], _ride = _p.ground && _p.out_t == 0 && !is_undefined(_p.on) && _p.on != ledge && holds(_p.on);
        buffer_write(_b, buffer_u16, _ride ? number(_p.on) : 0);
        buffer_write(_b, buffer_f32, _ride ? _p.x - from_side(me, _p.on.d) : _p.x);
        buffer_write(_b, buffer_f32, _p.y);
        buffer_write(_b, buffer_f32, _p.vx);
        buffer_write(_b, buffer_f32, _p.vy);
        buffer_write(_b, buffer_s8, _p.facing);
        buffer_write(_b, buffer_u8, (_p.ground ? 1 : 0) + (_p.lift ? 2 : 0) + (_p.gone ? 4 : 0));
        buffer_write(_b, buffer_u8, _p.tongue_t);
        buffer_write(_b, buffer_u16, round(_p.tongue_len));
        buffer_write(_b, buffer_u16, _p.tongue_max);
        buffer_write(_b, buffer_u16, _p.long_t);
        buffer_write(_b, buffer_u16, _p.high_t);
        buffer_write(_b, buffer_u8, _p.blown_t);
        buffer_write(_b, buffer_u8, _p.safe_t);
        buffer_write(_b, buffer_u8, _p.out_t);
        buffer_write(_b, buffer_u8, _p.parry_t);
        buffer_write(_b, buffer_u8, _p.parry_safe);
        buffer_write(_b, buffer_u8, _p.parry_flash);
        var _n = min(array_length(_p.sack), 255);
        buffer_write(_b, buffer_u8, _n);
        for (var _i = 0; _i < _n; _i++) buffer_write(_b, buffer_u8, _p.sack[_i]);
        buffer_write(_b, buffer_u16, _p.note_t);
        buffer_write(_b, buffer_u32, _p.note_col);
        buffer_write(_b, buffer_string, (_p.note_t > 0) ? _p.note : "");
    };

    static read_snake = function(_b)
    {
        var _p = snakes[1 - me], _was_ground = _p.ground, _was_vy = _p.vy, _was_tongue = _p.tongue_t, _was_parry = _p.parry_t, _was_long = _p.long_t, _was_high = _p.high_t, _was_sack = array_length(_p.sack);
        var _on_no = buffer_read(_b, buffer_u16), _x = buffer_read(_b, buffer_f32), _y = buffer_read(_b, buffer_f32), _on = (_on_no == 0) ? ledge : peer_find(plats, _on_no);
        _p.vx = buffer_read(_b, buffer_f32);
        _p.vy = buffer_read(_b, buffer_f32);
        _p.facing = buffer_read(_b, buffer_s8);
        var _bits = buffer_read(_b, buffer_u8);
        _p.ground = (_bits & 1) != 0;
        _p.lift = (_bits & 2) != 0;
        if ((_bits & 4) != 0 && !_p.gone) { _p.gone = true; sound("die"); puff(_p.x, GODS_H - 6, 24, make_colour_rgb(190, 230, 255), 4); }
        _p.tongue_t = buffer_read(_b, buffer_u8);
        _p.tongue_len = buffer_read(_b, buffer_u16);
        _p.tongue_max = buffer_read(_b, buffer_u16);
        _p.long_t = buffer_read(_b, buffer_u16);
        _p.high_t = buffer_read(_b, buffer_u16);
        _p.blown_t = buffer_read(_b, buffer_u8);
        _p.safe_t = buffer_read(_b, buffer_u8);
        _p.out_t = buffer_read(_b, buffer_u8);
        _p.parry_t = buffer_read(_b, buffer_u8);
        _p.parry_safe = buffer_read(_b, buffer_u8);
        _p.parry_flash = buffer_read(_b, buffer_u8);
        _p.sack = [];
        repeat (buffer_read(_b, buffer_u8)) array_push(_p.sack, buffer_read(_b, buffer_u8));
        _p.note_t = buffer_read(_b, buffer_u16);
        _p.note_col = buffer_read(_b, buffer_u32);
        _p.note = buffer_read(_b, buffer_string);

        // (The platform is new, or gone: then it stays where it was, until the next packet.)
        _p.net_t = 0;
        if (_on_no == 0) { _p.net_x = _x; _p.net_y = _y; }
        else if (!is_undefined(_on)) { _p.net_x = from_side(_p.pid, _on.d) + _x; _p.net_y = _on.y - 12; }
        _p.on = _on;

        if (winner >= 0)
        {
            // (Its PC may not know yet that it's over.)
            _p.tongue_t = 0;
            _p.tongue_len = 0;
            _p.parry_t = 0;
            return;
        }
        // What is heard of it, as on one PC. (A jump: up all of a sudden.)
        if (!_p.ground && _p.out_t == 0 && _p.blown_t == 0 && _p.vy < 0 && (_was_ground || _p.vy < _was_vy - 4))
        {
            sound(_p.lift ? "spring" : "jump");
            puff(_p.net_x, _p.net_y + 12, 4, c_white, 1.4);
        }
        if (_p.tongue_t > 0 && _was_tongue == 0) sound("tongue");
        if (_p.parry_t > 0 && _was_parry == 0) sound("guard");
        if (_p.long_t > _was_long + 20 || _p.high_t > _was_high + 20) sound("oneup");
        if (array_length(_p.sack) > _was_sack) sound("gem");
    };

    // ---------- What the PCs tell each other ----------

    static write = function(_b)
    {
        if (is_host) write_column(_b);
        write_plats(_b);
        write_things(_b);
        write_magic(_b);
        write_snake(_b);
    };

    static read = function(_b)
    {
        if (!is_host) read_column(_b);
        read_plats(_b);
        read_things(_b);
        read_magic(_b);
        read_snake(_b);
    };

    /// An event from the other PC.
    static heard = function(_e)
    {
        var _p = snakes[1 - me];
        if (_e.k == "home")
        {
            // (Also when it's over: the last one is still to be seen.)
            hang(_p, _e.g);
            if (array_length(_p.gems) >= GODS_WIN) won(_p);
            return;
        }
        if (winner >= 0) return;
        switch (_e.k)
        {
            case "poke":
                claims_heard++;
                if (is_host) { if (_e.h) robbed(_p, _e.g); else bounced(_p, _e.g); }
                else if (_e.h) show_robbed(_p, _e.g); else show_bounced(_p, _e.g);
                break;
            case "breathe": breathe(me, _e.g); break;
            case "mag":
                array_push(magic, { no: _e.i, kind: _e.w, god: _e.g, pid: _p.pid, x: _e.x, y: _e.y, vx: _e.vx, vy: _e.vy, age: 0, wait: _e.z, back: false });
                if (_e.w == "breath") { sound("throw_"); sound("hiss"); } else sound((_e.w == "star") ? "whip" : "chat");
                break;
            case "back":
                remove_magic(_e.i);
                array_push(magic, { no: _e.i, kind: _e.w, god: _e.g, pid: me, x: _e.x, y: _e.y, vx: _e.vx, vy: _e.vy, age: 0, wait: 0, back: true });
                sound("throw_");
                break;
            case "gone":
                remove_magic(_e.i);
                if (_e.b) puff(_e.x, _e.y, 16, c_white, 3);
                break;
            case "block":
                sound("parry");
                puff(_e.x, _e.y, 8, make_colour_rgb(200, 240, 255), 2.6);
                break;
            case "blow":
                sound("hurt");
                puff(_e.x, _e.y, 22, xmas_god_colour(_e.g), 3.4);
                break;
            case "fury": fury(_e.g, _e.p); break;
            case "vines":
                for (var _i = 0; _i < array_length(_e.v); _i++) array_push(vines, { pid: _p.pid, x: _e.v[_i][0], high: _e.v[_i][1], t: _e.v[_i][2] });
                break;
            case "treat": treat = _e.w; break;
            case "fell":
                sound("die");
                puff(_e.x, GODS_H - 6, 24, make_colour_rgb(190, 230, 255), 4);
                for (var _i = 0; _i < array_length(_e.s); _i++) puff(_e.x, GODS_H - 10, 10, xmas_god_colour(_e.s[_i]), 5);
                if (array_length(_e.s) > 0) xmas_sfx("glass");
                break;
            case "won": gods_won(snakes[_e.w]); break;      // (from the host)
        }
    };

    draw_paused = function() { xmas_event_net_draw_paused(snakes[1 - me].who); };
    draw_results_keys = function(_again, _back) { xmas_event_net_draw_keys(_again, _back); };
}
