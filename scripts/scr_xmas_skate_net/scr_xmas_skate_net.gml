/// ROCKIN' AROUND THE HISS-MAS TREE ONLINE: the skating races (scr_xmas_skate) and the hockey match (scr_xmas_hockey) on
/// two PCs, over the game's own online link (see "Online game" in obj_game's Create, and scr_net). The host is player 1, its
/// friend player 2, and both PCs show the same screen.
///
/// Here the two snakes touch all the time: they bump, grab each other's tail, and fight for one puck. So it works in
/// another way than the other games. The host's PC plays the game, and what happens there is what happens:
///  - the friend's PC sends its player's keys, step by step, each marked with the step it's for. The host uses them in just that
///    step;
///  - about 30 times a second the host sends how everything is (io, below), and in which step that was;
///  - the friend's PC doesn't wait for that: it plays the same game itself, a few steps ahead of the host, so that its keys
///    answer at once and get to the host in time. When the host's news comes, it takes that, and plays the steps since then once
///    more, with its own keys and what the host's player last held (read). What that moves is not seen to jump: it slides there in
///    a few steps (offs);
///  - chance is the same on both PCs: every step has its own random seed. So mostly both think of the same;
///  - goals, and who won, only the host decides (decides, in HissSkate);
///  - sounds and big bursts of snow are heard and seen as the friend's PC plays its steps. The host sends its own too (fx), for
///    those that the friend's PC didn't foresee.
/// So there's nothing here about the rules, and new rules in scr_xmas_skate and scr_xmas_hockey work online by themselves.
/// But a new variable that a step changes and needs again must be in the lists below (XSKATE_SNAKE and so on), or the friend's
/// PC doesn't hear of it. In both cases raise NET_VERSION (scr_net) and XSKATE_VERSION together, as both copies
/// must play the same way.
#macro XSKATE_VERSION 34        // the oldest NET_VERSION that can play it
#macro XSKATE_SPARE 1           // steps the friend's keys should be early...
#macro XSKATE_TUNE 50           // ... and how many steps it looks at that, before it changes how far ahead it plays
#macro XSKATE_STALL 45          // the most steps the friend's PC plays ahead of the host's news
#macro XSKATE_JUMP 130          // what is farther off than this jumps, and doesn't slide
#macro XSKATE_KEYS_SENT 16      // the friend's keys of so many steps go in each packet, as some get lost
#macro XSKATE_FX_STEPS 10       // steps a sound is sent again
#macro XSKATE_SAME 14           // a sound the host sends is one heard here already, if that was at most so many steps from it

// The keys, as bits. The first ones are held, the others (from XSKATE_PRESSED) only count in the step they're pressed.
#macro XSKATE_KEYS ["left", "right", "up", "down", "jump_held", "tongue_held", "roll_held", "jump_pressed", "tongue", "dash", "skip", "parry", "boost"]
#macro XSKATE_HELD 127

// What a step changes, as "name:type". f: a number, i: a whole number (up to 32767), b: true or false, s: a text, e: one of XSKATE_WORDS.
#macro XSKATE_WORDS ["", "skate", "held", "out", "snow", "water", "down", "intro", "ready", "go", "over", "free", "snake", "bumble", "keeper", "ref", "net", "idle", "fetch", "carry", "chase", "hug", "home", "off", "in", "amok", "leave", "done", "cones", "under", "wait", "lift", "drop", "back"]
#macro XSKATE_BOTH "phase:e t:f winner:i end_t:i time:f shake:i"
#macro XSKATE_SNAKE "x:f y:f z:f vx:f vy:f vz:f h:f pace:f p:f dist:f spin:f state:e face:i knock_t:i blink:i cold_t:i falls:i note_t:i"
#macro XSKATE_RACER "how:e out_t:i fly:i stuck:i hop:i tuck:b steer:i draft:f fast:b dust:b goo:b rail_t:i safe_t:i slip:i slip_t:i slip_v:f boost_t:f buffer:i from_x:f from_y:f to_x:f to_y:f lick_t:i lick_a:f lick_far:f lick_cd:i tired_t:i tip_x:f tip_y:f tow_t:i tow_a:f tow_r:f tow_side:i laps:i"
#macro XSKATE_PLAYER "goals:i shots:i charge:i dash_t:i dash_cd:i hug_t:i shy_t:i ice_t:i no_t:i swing_t:i aim:f hat:b helmet_z:f stick_z:f"
#macro XSKATE_RACE "behind:f last_lap:b cocoa_t:i ice_t:i"
#macro XSKATE_MACHINE "state:e x:f y:f z:f dir:f pace:f t:i turn:f turn_t:i face:i"
#macro XSKATE_MAN "on:b x:f y:f z:f p:f r:f pace:f slip_t:i face:i note_t:i note:s"
#macro XSKATE_FAIR "turn:f spin:f lap:i show:f pud_t:i wind:i"
#macro XSKATE_HOLE "x:f y:f look:i was:i who:i age:i stay:f seal:f"
#macro XSKATE_MUG "x:f y:f fly:i from:i age:i"
#macro XSKATE_PUD "x:f y:f z:f from_x:f from_y:f from_z:f to_x:f to_y:f fly:i age:i flip:i"
#macro XSKATE_KIDS "go:f cd:i who:i wind:i"
#macro XSKATE_SNOW "x:f y:f z:f from_x:f from_y:f from_z:f to_x:f to_y:f fly:i"
#macro XSKATE_BALL "x:f y:f z:f vx:f vy:f vz:f from_x:f from_y:f from_z:f to_x:f to_y:f look:i age:i up:b hit_t:i"
#macro XSKATE_GIANT "awake:b wake:f state:e t:i cd:i who:i x:f y:f arm:i glee:i"
#macro XSKATE_MATCH "clock_t:i stop_t:i scorer:i zoom:f wipe:f lift:f crack:i"
#macro XSKATE_PUCK "x:f y:f z:f vx:f vy:f vz:f state:e who:i turn:f spin:f by:i free_t:i shot:i lob:f"
#macro XSKATE_REF "x:f y:f face:i up:i on:b walk:b"
#macro XSKATE_KEEPER "x:f y:f cast_t:i save_t:i wall_cd:i freeze_cd:i chill_t:i in_t:i hold_t:i seen:i block:i slack:i show:f saves:i"
#macro XSKATE_BUMBLE "x:f y:f hx:f hy:f h:f face:i state:e t:i cd:i p:i odd:i show:b no:i z:f roll:f say:s"
#macro XSKATE_WALL "x:f y:f age:i k:i"

/// True if the friend's copy of the game doesn't know this game (or plays it another way).
function xmas_skate_net_old() { return obj_game.net.peer_version < XSKATE_VERSION; }

/// The host starts level _level: from the room, or after another.
function xmas_skate_net_begin(_level = 0)
{
    with (obj_game)
    {
        // (The usual room's number keys go up to 9, but never to the secret hockey match.)
        _level = clamp(_level, 0, xmas_skate_races() - ((state == "online" && xmas.room_page == "") ? 1 : 0));
        if (xmas_skate_net_old()) { play_sfx(sfx.wrong); return; }
        // (First both see how it's played, if they haven't. A rematch in hockey starts without its intro.)
        var _learn = xmas_skate_learn(_level), _intro = state != "xskate" || xmas.skate == undefined || xmas.skate.level != _level, _seed = irandom(1000000000);
        xmas.event_serial++;
        net_event({ t: "xw", k: "skate", n: xmas.event_serial, c: character, l: _level, r: _seed, i: _intro, h: _learn });
        xmas_skate_net_open(character, _level, xmas.event_serial, _seed, _intro, _learn);
    }
}

/// Both PCs: the game begins. _first: the host's snake; _seed: for all that is chance.
function xmas_skate_net_open(_first, _level, _serial, _seed, _intro, _learn)
{
    with (obj_game)
    {
        xmas_event_net_carry_on();
        xmas_skate_free();
        xmas.skate = xmas_skate_net_make(_first, _level, _serial, _seed, _intro, net_mode == "host");
        if (_learn) xmas.skate.howto = xmas_skate_howto(_first, my_pid, _level);
        state = "xskate";
        xmas_games_music();
    }
}

/// One step of an online race or match: playing, paused or on its results.
function xmas_skate_net_step(_menu, _pause)
{
    with (obj_game)
    {
        var _g = xmas.skate;
        if (xmas_howto_net_step(_g, _menu)) return;
        if (xmas_event_net_paused(_g, _menu, _pause)) return;
        if (xmas_hockey_page_step(_g, _menu)) return;
        if (_g.phase != "over")
        {
            if (_pause) net_pause(true); else _g.step();
            return;
        }
        _g.over_t++;
        _g.move_bits();
        xmas_skate_ending(_g);
        // (Not straight away: Enter's helpers, Space and A, are Jump too.)
        if (_g.over_t <= 70) return;
        if (_menu.back) { xmas_event_net_leave(_g); return; }
        if (net_mode != "host") return;
        if (_menu.ok) { play_sfx(sfx.select); xmas_skate_net_begin(_g.level + 1); return; }
        // (In the chat the numbers are only numbers.)
        if (chat_open || note_open) return;
        for (var _i = 0; _i < xmas_skate_races(); _i++) if (keyboard_check_pressed(ord("1") + _i)) { play_sfx(sfx.select); xmas_skate_net_begin(_i); return; }
    }
}

/// The list _text ("name:type name:type ...") as an array of [name, type]; it is only taken apart once.
function xmas_skate_net_list(_text)
{
    static _done = {};
    var _all = _done[$ _text];
    if (_all != undefined) return _all;
    _all = string_split(_text, " ");
    for (var _i = 0; _i < array_length(_all); _i++) _all[_i] = string_split(_all[_i], ":");
    _done[$ _text] = _all;
    return _all;
}

/// Writes (_w) what _text lists of struct _o into _b, or reads it from there.
/// (real: a whole number read from a buffer is an integer, and 5 / 18 of those is 0.)
function xmas_skate_net_io(_b, _w, _o, _text)
{
    static _words = XSKATE_WORDS;
    var _all = xmas_skate_net_list(_text);
    for (var _i = 0; _i < array_length(_all); _i++)
    {
        var _n = _all[_i][0];
        switch (_all[_i][1])
        {
            case "f": if (_w) buffer_write(_b, buffer_f32, _o[$ _n]); else _o[$ _n] = buffer_read(_b, buffer_f32); break;
            case "i": if (_w) buffer_write(_b, buffer_s16, clamp(round(_o[$ _n]), -32768, 32767)); else _o[$ _n] = real(buffer_read(_b, buffer_s16)); break;
            case "b": if (_w) buffer_write(_b, buffer_u8, _o[$ _n] ? 1 : 0); else _o[$ _n] = buffer_read(_b, buffer_u8) == 1; break;
            case "s": if (_w) buffer_write(_b, buffer_string, _o[$ _n] ?? ""); else _o[$ _n] = buffer_read(_b, buffer_string); break;
            case "e": if (_w) buffer_write(_b, buffer_u8, max(0, array_get_index(_words, _o[$ _n]))); else _o[$ _n] = _words[buffer_read(_b, buffer_u8)]; break;
        }
    }
}

/// The same for an array of structs, as many as there are.
function xmas_skate_net_io_all(_b, _w, _array, _text)
{
    if (_w) buffer_write(_b, buffer_u8, array_length(_array));
    else
    {
        var _n = buffer_read(_b, buffer_u8), _had = array_length(_array);
        array_resize(_array, _n);
        for (var _i = _had; _i < _n; _i++) _array[_i] = {};
    }
    for (var _i = 0; _i < array_length(_array); _i++) xmas_skate_net_io(_b, _w, _array[_i], _text);
}

/// The same for an array of numbers, always as many.
function xmas_skate_net_io_nums(_b, _w, _array)
{
    for (var _i = 0; _i < array_length(_array); _i++) if (_w) buffer_write(_b, buffer_f32, _array[_i]); else _array[@ _i] = buffer_read(_b, buffer_f32);
}

/// A race or a match on two PCs: the ordinary one, with some of its functions put in the place of the ordinary ones. The plain_...
/// are its own. _host: true on the host's PC.
function xmas_skate_net_make(_first, _level, _serial, _seed, _intro, _host)
{
    // (The same seed makes the same crowd, the same thin ice...)
    var _chance = irandom(2147483646);
    random_set_seed(_seed);
    var _game = xmas_skate_make(_first, _level, _intro);
    random_set_seed(_chance);
    with (_game)
    {
        serial = _serial;
        is_host = _host;
        me = _host ? 0 : 1;             // this PC's snake
        decides = _host;
        seed = _seed;
        peer_tick = -1;                 // the newest packet read
        tick = 0;                       // the steps played
        now = [0, 0];                   // both players' keys in this step
        latch = 0;                      // keys pressed since the last step
        peer_held = 0;                  // what the other player held when last heard of
        fx = [];                        // sounds and bursts: the host's, to send; the friend's: heard here already
        fx_no = 0;                      // the number of the last one (friend: the last one read)
        fx_on = true;                   // false while the friend's PC plays steps once more
        // The host: the friend's keys, by step (& 63), the step each is for, the newest one, presses that came too late, and how
        // early the keys were at the least since the last packet.
        // The friend: its own keys, by step.
        keys = array_create(64, 0);
        keys_at = array_create(64, -1);
        keys_top = 0;
        keys_late = 0;
        early = 999;
        // The friend: the newest step the host told of, how early its keys got there at the least, for how long it has been
        // looking at that, and how many steps it still has to catch up (or to wait, less than 0).
        host_tick = -1;
        least = 999;
        tune_t = 0;
        owed = 0;
        offs = [];                      // how far from its place each thing is drawn: see movers

        // ---------- The keys ----------

        /// This player's keys now, as bits.
        read_me = function()
        {
            static _names = XSKATE_KEYS;
            var _c = rules.hockey ? xmas_hockey_controls(0, 1) : read_controls(0, 1), _bits = 0;
            for (var _i = 0; _i < array_length(_names); _i++) if (_c[$ _names[_i]] ?? false) _bits |= 1 << _i;
            return _bits;
        };

        controls = function(_p)
        {
            static _names = XSKATE_KEYS;
            var _c = {}, _bits = now[_p.pid];
            for (var _i = 0; _i < array_length(_names); _i++) _c[$ _names[_i]] = (_bits & (1 << _i)) != 0;
            return _c;
        };

        key_set = function(_pid) { return (_pid == me) ? "p1" : ""; };
        label = function(_pid) { return (_pid == me) ? "YOU" : "FRIEND"; };
        chooses = function() { return is_host; };

        // ---------- The steps ----------

        plain_step = step;
        /// Plays step number tick. _fx: with its sounds.
        play = function(_fx)
        {
            fx_on = _fx;
            var _chance = irandom(2147483646);
            random_set_seed((seed + tick * 48271) mod 2147483647);
            plain_step();
            random_set_seed(_chance);
            fx_on = true;
        };

        step = function()
        {
            latch |= read_me();
            if (is_host)
            {
                tick++;
                var _i = tick & 63, _bits = peer_held;
                early = min(early, keys_top - tick);
                if (keys_at[_i] == tick) { _bits = keys[_i]; peer_held = _bits & XSKATE_HELD; }
                now = [latch, _bits | keys_late];
                keys_late = 0;
                latch = 0;
                play(true);
                while (array_length(fx) > 0 && fx[0].at < tick - XSKATE_FX_STEPS) array_delete(fx, 0, 1);
                return;
            }
            for (var _i = 0; _i < array_length(offs); _i++) { offs[_i][0] *= 0.82; offs[_i][1] *= 0.82; }
            while (array_length(fx) > 0 && fx[0].at < tick - 120) array_delete(fx, 0, 1);
            // How many steps: one, but a bit more or less until it's as far ahead as it should be.
            var _n = 1;
            if (owed != 0 && (abs(owed) > 12 || current_step() mod 2 == 0))
            {
                if (owed > 0) { _n = 2; owed--; } else { _n = 0; owed++; }
            }
            repeat (_n)
            {
                if (phase == "over" || (host_tick >= 0 && tick - host_tick >= XSKATE_STALL)) break;
                tick++;
                keys[tick & 63] = latch;
                keys_at[tick & 63] = tick;
                now = [peer_held, latch];
                latch &= XSKATE_HELD;
                play(true);
            }
            if (_n > 0) latch = 0;
        };

        /// (Counts the times it's asked.)
        steps_asked = 0;
        current_step = function() { return ++steps_asked; };

        // ---------- Sounds and snow ----------

        /// Something heard or seen in this step: true if it should be. (_key: what it is; _e: how to do it again on the friend's PC.)
        noted = function(_key, _e)
        {
            if (!fx_on) return false;
            _e.key = _key;
            _e.at = tick;
            if (is_host) _e.no = ++fx_no;
            array_push(fx, _e);
            return true;
        };

        plain_sound = sound;
        sound = function(_name) { if (noted(_name, { kind: 0, name: _name })) plain_sound(_name); };
        plain_chime = chime;
        chime = function(_name) { if (noted("x" + _name, { kind: 1, name: _name })) plain_chime(_name); };
        plain_puff = puff;
        puff = function(_x, _y, _n, _col = c_white, _force = 2.4)
        {
            if (_n >= 8) noted("p" + string(_n) + "," + string(_col), { kind: 2, x: _x, y: _y, n: _n, col: _col, force: _force });
            plain_puff(_x, _y, _n, _col, _force);
        };
        plain_music = music;
        fast_music = false;
        music = function(_pitch) { if (!fast_music) { fast_music = true; plain_music(_pitch); } };
        plain_award = award;
        awarded = false;
        award = function(_who) { if (!awarded) { awarded = true; plain_award(_who); } };

        /// The friend: does what the host heard or saw, unless that was here already.
        catch_up = function(_e)
        {
            for (var _i = 0; _i < array_length(fx); _i++)
            {
                if (fx[_i].key != _e.key || abs(fx[_i].at - _e.at) > XSKATE_SAME) continue;
                array_delete(fx, _i, 1);
                return;
            }
            if (paused || tick - _e.at > 60) return;
            switch (_e.kind)
            {
                case 0: plain_sound(_e.name); break;
                case 1: plain_chime(_e.name); break;
                case 2: plain_puff(_e.x, _e.y, _e.n, _e.col, _e.force); break;
            }
        };

        write_fx = function(_b)
        {
            var _n = min(24, array_length(fx));
            buffer_write(_b, buffer_u8, _n);
            for (var _i = array_length(fx) - _n; _i < array_length(fx); _i++)
            {
                var _e = fx[_i];
                buffer_write(_b, buffer_u32, _e.no);
                buffer_write(_b, buffer_u8, clamp(tick - _e.at, 0, 255));
                buffer_write(_b, buffer_u8, _e.kind);
                if (_e.kind < 2) { buffer_write(_b, buffer_string, _e.name); continue; }
                buffer_write(_b, buffer_s16, _e.x);
                buffer_write(_b, buffer_s16, _e.y);
                buffer_write(_b, buffer_u8, _e.n);
                buffer_write(_b, buffer_u32, _e.col);
                buffer_write(_b, buffer_f32, _e.force);
            }
        };

        /// The ones not read yet.
        read_fx = function(_b, _tick)
        {
            var _new = [];
            repeat (buffer_read(_b, buffer_u8))
            {
                // (One by one: in a struct's braces the order they're read in isn't sure.)
                var _no = buffer_read(_b, buffer_u32);
                var _at = _tick - buffer_read(_b, buffer_u8);
                var _kind = buffer_read(_b, buffer_u8);
                var _e = { at: _at, kind: _kind, key: "" };
                if (_e.kind < 2) { _e.name = buffer_read(_b, buffer_string); _e.key = ((_e.kind == 1) ? "x" : "") + _e.name; }
                else
                {
                    _e.x = real(buffer_read(_b, buffer_s16));
                    _e.y = real(buffer_read(_b, buffer_s16));
                    _e.n = real(buffer_read(_b, buffer_u8));
                    _e.col = real(buffer_read(_b, buffer_u32));
                    _e.force = buffer_read(_b, buffer_f32);
                    _e.key = "p" + string(_e.n) + "," + string(_e.col);
                }
                if (_no <= fx_no) continue;
                fx_no = _no;
                array_push(_new, _e);
            }
            return _new;
        };

        // ---------- The packets ----------

        /// All that a step changes: into _b (_w), or from it.
        io = function(_b, _w)
        {
            xmas_skate_net_io(_b, _w, self, XSKATE_BOTH);
            xmas_skate_net_io_nums(_b, _w, cheer);
            for (var _i = 0; _i < 2; _i++)
            {
                var _p = snakes[_i];
                xmas_skate_net_io(_b, _w, _p, XSKATE_SNAKE);
                xmas_skate_net_io(_b, _w, _p, rules.hockey ? XSKATE_PLAYER : XSKATE_RACER);
                for (var _k = 0; _k < array_length(_p.segs); _k++) xmas_skate_net_io_nums(_b, _w, _p.segs[_k]);
                if (_p.note_t <= 0) continue;
                if (_w) { buffer_write(_b, buffer_string, _p.note); buffer_write(_b, buffer_u32, _p.note_col); }
                else { _p.note = buffer_read(_b, buffer_string); _p.note_col = real(buffer_read(_b, buffer_u32)); }
            }
            xmas_skate_net_io(_b, _w, fair, XSKATE_FAIR);
            if (rules.hockey)
            {
                xmas_skate_net_io(_b, _w, self, XSKATE_MATCH);
                xmas_skate_net_io_nums(_b, _w, drop);
                xmas_skate_net_io(_b, _w, puck, XSKATE_PUCK);
                xmas_skate_net_io(_b, _w, ref, XSKATE_REF);
                for (var _i = 0; _i < 2; _i++) xmas_skate_net_io(_b, _w, keepers[_i], XSKATE_KEEPER);
                xmas_skate_net_io_all(_b, _w, bumbles, XSKATE_BUMBLE);
                xmas_skate_net_io_all(_b, _w, walls, XSKATE_WALL);
                return;
            }
            xmas_skate_net_io(_b, _w, self, XSKATE_RACE);
            xmas_skate_net_io(_b, _w, machine, XSKATE_MACHINE);
            xmas_skate_net_io(_b, _w, man, XSKATE_MAN);
            xmas_skate_net_io_nums(_b, _w, fair.grown);
            // (Which penguin on the carousel holds a pudding: none, or one.)
            if (_w) buffer_write(_b, buffer_s8, (array_length(fair.hold) > 0) ? fair.hold[0] : -1);
            else { var _h = real(buffer_read(_b, buffer_s8)); fair.hold = (_h < 0) ? [] : [_h]; }
            xmas_skate_net_io_all(_b, _w, holes, XSKATE_HOLE);
            xmas_skate_net_io_all(_b, _w, mugs, XSKATE_MUG);
            xmas_skate_net_io_all(_b, _w, puddings, XSKATE_PUD);
            xmas_skate_net_io_all(_b, _w, balloons, XSKATE_BALL);
            xmas_skate_net_io(_b, _w, kids, XSKATE_KIDS);
            xmas_skate_net_io_all(_b, _w, snows, XSKATE_SNOW);
            if (rules[$ "track"] ?? false)
            {
                xmas_skate_net_io(_b, _w, giant, XSKATE_GIANT);
                xmas_skate_net_io_nums(_b, _w, giant.taps);
                xmas_skate_net_io_nums(_b, _w, short.hit);
                xmas_skate_net_io_nums(_b, _w, short.want);
            }
            // The judges' cards.
            if (_w) buffer_write(_b, buffer_u8, cards.t); else cards.t = real(buffer_read(_b, buffer_u8));
            if (cards.t > 0) for (var _i = 0; _i < 3; _i++)
            {
                if (_w) { buffer_write(_b, buffer_u16, cards.seats[_i]); buffer_write(_b, buffer_string, cards.text[_i]); }
                else { cards.seats[_i] = real(buffer_read(_b, buffer_u16)); cards.text[_i] = buffer_read(_b, buffer_string); }
            }
            // The smooth ice, in 3 bytes each: there can be a lot of it.
            if (_w) buffer_write(_b, buffer_u8, array_length(shine)); else { shine = array_create(buffer_read(_b, buffer_u8)); }
            for (var _i = 0; _i < array_length(shine); _i++)
            {
                if (_w) { var _s = shine[_i]; buffer_write(_b, buffer_s8, round(_s.x / 5)); buffer_write(_b, buffer_s8, round(_s.y / 5)); buffer_write(_b, buffer_u8, _s.life div 2); }
                else { var _x = real(buffer_read(_b, buffer_s8)) * 5, _y = real(buffer_read(_b, buffer_s8)) * 5, _life = real(buffer_read(_b, buffer_u8)) * 2; shine[_i] = { x: _x, y: _y, life: _life }; }
            }
        };

        write = function(_b)
        {
            buffer_write(_b, buffer_u32, tick);
            if (!is_host)
            {
                var _n = min(XSKATE_KEYS_SENT, tick);
                buffer_write(_b, buffer_u8, _n);
                for (var _i = tick - _n + 1; _i <= tick; _i++) buffer_write(_b, buffer_u16, keys[_i & 63]);
                return;
            }
            buffer_write(_b, buffer_u16, now[0] & XSKATE_HELD);
            buffer_write(_b, buffer_s16, clamp(early, -999, 999));
            early = 999;
            write_fx(_b);
            io(_b, true);
        };

        read = function(_b)
        {
            var _tick = real(buffer_read(_b, buffer_u32));
            if (is_host)
            {
                // The friend's keys. A press that comes too late still counts, in the next step.
                var _n = buffer_read(_b, buffer_u8);
                for (var _i = _tick - _n + 1; _i <= _tick; _i++)
                {
                    var _bits = buffer_read(_b, buffer_u16);
                    if (_i <= keys_top) continue;
                    if (_i > tick) { keys[_i & 63] = _bits; keys_at[_i & 63] = _i; }
                    else { keys_late |= _bits & ~XSKATE_HELD; peer_held = _bits & XSKATE_HELD; }
                }
                keys_top = max(keys_top, _tick);
                return;
            }
            // (While the pages are shown nothing happens yet.)
            if (_tick <= host_tick || howto != undefined) return;
            var _first_news = host_tick < 0;
            host_tick = _tick;
            peer_held = buffer_read(_b, buffer_u16);
            var _early = real(buffer_read(_b, buffer_s16)), _new = read_fx(_b, _tick);

            // Where everything is seen now.
            var _all = movers(), _seen = [];
            for (var _i = 0; _i < array_length(_all); _i++) { var _o = off(_i); array_push(_seen, [_all[_i].x + _o[0], _all[_i].y + _o[1]]); }

            // As it was at the host's, and from there on to now. (The first time, on to where its keys will be in time.)
            io(_b, false);
            var _to = max(tick, _tick);
            if (_first_news || _to <= _tick) _to = max(_to, _tick + clamp(ceil(obj_game.net.ping_ms * 0.06) + 3, 3, 30));
            for (var _i = tick + 1; _i <= _to; _i++) { keys[_i & 63] = keys[tick & 63] & XSKATE_HELD; keys_at[_i & 63] = _i; }
            var _bits = bits, _marks = marks;
            marks = [];
            for (tick = _tick + 1; tick <= _to && phase != "over"; tick++)
            {
                bits = [];
                now = [peer_held, keys[tick & 63]];
                play(false);
            }
            tick = _to;
            bits = _bits;
            marks = _marks;
            if (!rules.hockey && last_lap) music(SKATE_LAST_LAP);

            _all = movers();
            for (var _i = 0; _i < array_length(_all); _i++)
            {
                var _o = off(_i);
                if (_i >= array_length(_seen)) { _o[@ 0] = 0; _o[@ 1] = 0; continue; }
                _o[@ 0] = _seen[_i][0] - _all[_i].x;
                _o[@ 1] = _seen[_i][1] - _all[_i].y;
                if (_first_news || point_distance(0, 0, _o[0], _o[1]) > XSKATE_JUMP) { _o[@ 0] = 0; _o[@ 1] = 0; }
            }
            for (var _i = 0; _i < array_length(_new); _i++) catch_up(_new[_i]);

            // Is it as far ahead as it should be?
            if (_early > 900 || owed != 0) return;
            tune_t++;
            if (tune_t <= 0) return;            // (what was changed last isn't in the news yet)
            least = min(least, _early);
            // (Too late is bad, too early only a little slower: so it's quick to hurry, and slow to wait.)
            if (least >= 0 && tune_t < XSKATE_TUNE) return;
            if (least < 0) owed = XSKATE_SPARE - least; else if (least > XSKATE_SPARE + 1) owed = XSKATE_SPARE - least;
            least = 999;
            tune_t = -ceil(max(0, obj_game.net.ping_ms) * 0.03) - 6 - abs(owed);
        };

        heard = function(_e) { xmas_hockey_page_event(self, _e); };     // (only the page after the last race goes as events)

        // ---------- Drawing ----------

        /// All that slides to its place, always in the same order.
        movers = function()
        {
            var _all = [snakes[0], snakes[1]];
            if (rules.hockey) { array_push(_all, puck, keepers[0], keepers[1]); for (var _i = 0; _i < array_length(bumbles); _i++) array_push(_all, bumbles[_i]); }
            else array_push(_all, machine, man);
            return _all;
        };

        /// How far from its place number _i of them is drawn: [x, y].
        off = function(_i)
        {
            while (array_length(offs) <= _i) array_push(offs, [0, 0]);
            return offs[_i];
        };

        plain_draw = draw;
        draw = function()
        {
            if (is_host) { plain_draw(); return; }
            var _all = movers(), _was = [];
            for (var _i = 0; _i < array_length(_all); _i++)
            {
                var _m = _all[_i], _o = off(_i);
                array_push(_was, [_m.x, _m.y]);
                _m.x += _o[0];
                _m.y += _o[1];
            }
            var _segs = [[], []];
            for (var _k = 0; _k < 2; _k++) for (var _i = 0; _i < array_length(snakes[_k].segs); _i++)
            {
                var _s = snakes[_k].segs[_i], _o = off(_k);
                array_push(_segs[_k], [_s[0], _s[1]]);
                _s[@ 0] += _o[0];
                _s[@ 1] += _o[1];
            }
            plain_draw();
            for (var _i = 0; _i < array_length(_all); _i++) { _all[_i].x = _was[_i][0]; _all[_i].y = _was[_i][1]; }
            for (var _k = 0; _k < 2; _k++) for (var _i = 0; _i < array_length(snakes[_k].segs); _i++) { var _s = snakes[_k].segs[_i]; _s[@ 0] = _segs[_k][_i][0]; _s[@ 1] = _segs[_k][_i][1]; }
        };

        draw_paused = function() { xmas_event_net_draw_paused(snakes[1 - me].who); };
        draw_results_keys = function(_again, _back) { xmas_event_net_draw_keys(_again, _back); };
    }
    return _game;
}
