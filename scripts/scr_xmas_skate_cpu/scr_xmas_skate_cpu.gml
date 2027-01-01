/// ROCKIN' AROUND THE HISS-MAS TREE AGAINST THE COMPUTER: the skating races (scr_xmas_skate, and scr_xmas_skate_track for the
/// Speedway) with Ari (see scr_xmas_cpu) as player 2. (For the hockey match: scr_xmas_hockey_cpu.)
///
/// xmas_skate_cpu_join puts him into an ordinary race, on any of the rinks. Only player 2's keys come from cpu_decide(), which each
/// step looks at the ice as a player would and says what it presses:
///  - every few steps he looks along the ice (cpu_look), no further than a player sees, and tries out in his head (cpu_ride) where
///    between the boards he could steer, and for how long he could boost. What costs the least time he does (cpu_plan).
///  - over holes and custard he hops, a bit too early or too late (slip); in the snow or the lake he taps Jump.
///  - he aims his tongue at cocoa, and at a snake in front of him.
///  - on the Speedway he may take the closed way (cpu_short), and has to hop over both rows of cones like anybody else.
/// In his head the ice is a straight lane: how far along it, and how far beside its middle (side: more than 0 is to the outside), which bends
/// under him (cpu_road). So it's the same for every rink.

/// How good he is: easy, normal and hard.
function xmas_skate_cpu_skills()
{
    static _all =
    [
        // ahead: how far along the ice he looks, and think: steps between two looks; miss: how much of what is in his way he only sees
        // at the last moment (0 to 1); wide: how far off he steers, and lazy: how much too far outside, the long way round; slip: steps his hops are off, at most twice that; tuck: how much of
        // the time he boosts, where he can; prize: how much he cares for cocoa; grab: how many chances for his tongue he takes, and
        // react: steps he needs for that; dodge: how many puddings, snowballs and fists he gets out of the way of; mean: how much
        // he bumps; tap: steps from one tap of Jump to the next, when he's stuck; short: how often he takes the closed way; cocky: this far ahead
        // he doesn't boost any more.
        { ahead: 170, think: 26, miss: 0.35, wide: 17, lazy: 20, slip: 5,   tuck: 0.05, prize: 0.2, grab: 0.15, react: 30, dodge: 0.15, mean: 0.1, tap: 20, short: 0,    cocky: 150 },
        { ahead: 240, think: 20, miss: 0.22, wide: 13, lazy: 13, slip: 3.5, tuck: 0.15, prize: 0.5, grab: 0.35, react: 20, dodge: 0.4,  mean: 0.3, tap: 14, short: 0.25, cocky: 400 },
        { ahead: 320, think: 15, miss: 0.1,  wide: 9,  lazy: 5,  slip: 2.4, tuck: 0.5,  prize: 0.9, grab: 0.7,  react: 12, dodge: 0.7,  mean: 0.6, tap: 9,  short: 0.7,  cocky: 1200 },
    ];
    return _all;
}

/// Puts Ari into the race _game, as player 2. _level: how good he is (1 to 3).
function xmas_skate_cpu_join(_game, _level)
{
    with (_game)
    {
        minds = [];             // what each snake has in mind, if the computer plays it
        for (var _i = 0; _i < 2; _i++) array_push(minds,
        {
            skill: xmas_skate_cpu_skills()[_level - 1],
            side: 0, off: 0, vs: 0, vn: 0,      // where he is beside the middle, how far from the lane's way he looks (degrees), and his speed along it and across
            list: [], look_p: 0, look_t: 0,     // what he saw when he last looked (see cpu_look), and from where, and steps since then
            think: 5,                           // steps until he looks again
            to: 0, err: 0, err_t: 0,            // where he steers, how far off he is with that, and for how many steps
            tuck_t: 0, mood_t: 0, hurry: false, // steps he still boosts; if he likes to, and for how many steps more
            lead: 5,                            // he hops so many steps before what's in his way
            tap_t: 20,                          // steps until he taps again
            chance: false, grabs: false, react_t: 0, hold_t: 0,     // a snake in reach of his tongue; if he takes it, after how many steps, and how long he holds it
            mug: false, licks: false,           // the same for cocoa
            wants: false, cut: false, leap: 11, // near the closed way; if he takes it; and how many steps before the cones he hops
        });

        // The lane, in even steps: [how much it bends (radians for each unit), the red lines inside and outside, and the boards].
        cpu_road = [];
        cpu_step = 10;
        if (variable_struct_exists(self, "line"))
        {
            cpu_step = line.step;
            for (var _i = 0; _i < line.n; _i++) { var _q = line.at[_i]; array_push(cpu_road, [_q.bend, -_q.w / 2, _q.w / 2, -_q.w / 2 - _q.snow_in, _q.w / 2 + _q.snow]); }
        }
        else
        {
            var _n = round(SKATE_LAP / 10);
            cpu_step = SKATE_LAP / _n;
            for (var _i = 0; _i < _n; _i++)
            {
                var _at = (_i + 0.5) * cpu_step, _long = pi * SKATE_MID, _in = (_at > SKATE_S && _at < SKATE_S + _long) || (_at > 3 * SKATE_S + _long && _at < 3 * SKATE_S + 2 * _long);
                array_push(cpu_road, [_in ? -1 / SKATE_MID : 0, SKATE_IN - SKATE_MID, SKATE_OUT - SKATE_MID, SKATE_WALL_IN + SKATE_ROOM - SKATE_MID, SKATE_WALL_OUT - SKATE_ROOM - SKATE_MID]);
            }
        }

        // (All the penguins are for the player. Nobody has ever cheered for Ari.)
        for (var _i = 0; _i < array_length(seats); _i++) if (seats[_i].who != snakes[0].who) seats[_i].who = snakes[0].who;

        controls = function(_p) { return (_p.pid == 0) ? read_controls(0, 1) : cpu_decide(_p); };
        key_set = function(_pid) { return (_pid == 0) ? "p1" : ""; };
        label = function(_pid) { return (_pid == 0) ? "YOU" : "CPU"; };
        award = function(_who) { obj_game.xmas.cpu_won[winner]++; };
        tally = function() { return xmas_cpu_score(); };

        // He has words of his own.
        race_tell = tell;
        tell = function(_p, _text, _col = c_white, _time = 60)
        {
            static _words =
            {
                go: ["EAT MY ICE!", "OUT OF MY WAY!", "BYE BYE!"],
                rail: ["WHO PUT THAT THERE?", "STUPID RAILING!", "OW! MY FANG!"],
                bump: ["ARI-VEDERCI!", "MOVE OVER!", "OOPS. NOT SORRY!"],
                hurt: ["HEY! THAT'S MY JOB!", "CHEATER!", "I'M TELLING GRANDMA!"],
                cocoa: ["ALL MINE!", "NO MARSHMALLOWS?"],
                tail: ["NOT THE TAIL!", "LET GO OF ME!"],
                snow: ["MMPF!", "I MEANT TO DO THAT!"],
                lake: ["C-C-COLD!", "MY GOATEE FROZE!"],
                flat: ["WHO BUILT THAT THING?", "MELT, YOU LUMP!"],
                eyes: ["LITTLE MONSTERS!", "MY EYES!"],
                goo: ["WHO THROWS PUDDING?!", "MY SKATES!"],
                last: ["TOO EASY!", "I'M ONLY WARMING UP!"],
                won: ["HISS HISS HISS!", "TOO SLOW!"],
                lost: ["IMPOSSIBLE!", "MY SKATES ARE BROKEN!"],
                phew: ["MISSED ME!", "TOO SLOW, FROSTY!"],
            };
            var _key = "";
            if (_p.pid == 1) switch (_text)
            {
                case "GO!": _key = "go"; break;
                case "OOF!": case "BRAKES!": case "RAILING!": case "CONES!": case "OUCH!": case "SPLAT!": case "BONK!": _key = "rail"; break;
                case "BUMP!": case "HIP CHECK!": case "MOVE IT!": _key = "bump"; break;
                case "WHOA!": case "HEY!": case "WAAAH!": case "RUNAWAY!": case "MY SCALES!": case "WHO LET THAT IN?!": _key = "hurt"; break;
                case "HOT COCOA!": _key = "cocoa"; break;
                case "MY TAIL!": _key = "tail"; break;
                case "HEADFIRST!": _key = "snow"; break;
                case "BRRRRR!": _key = "lake"; break;
                case "FLATTENED!": case "SNOW PANCAKE!": case "LIGHTS OUT!": _key = "flat"; break;
                case "SNOWBALL!": case "MY EYES!": case "BRAIN FREEZE!": _key = "eyes"; break;
                case "WHOOOA!": case "YUCK!": case "CUSTARD!": case "PUDDING!": _key = "goo"; break;
                case "LAST LAP!": if (snakes[1].dist > snakes[0].dist) _key = "last"; break;
                case "HISS-TORIC!": _key = "won"; break;
                case "NOOO!": _key = "lost"; break;
                case "MISSED ME!": case "TOO SLOW, FROSTY!": case "PHEW!": _key = "phew"; break;
            }
            if (_key != "") { var _list = _words[$ _key]; _text = _list[irandom(array_length(_list) - 1)]; _time = max(_time, 70); }
            race_tell(_p, _text, _col, _time);
        };

        // ---------- What he presses ----------

        /// The keys snake _p presses in this step.
        cpu_decide = function(_p)
        {
            var _c = { left: false, right: false, down: false, jump_pressed: false, tongue: false, tongue_held: false };
            if (phase != "go" || winner >= 0) return _c;
            var _b = minds[_p.pid], _sk = _b.skill;
            if (_p.state == "out")
            {
                // (Once he has seen where he is, he taps.)
                _b.think = 0;
                _b.wants = false;
                if (_p.out_t <= _p.fly) _b.tap_t = _sk.tap * 1.5;
                else if (--_b.tap_t <= 0) { _b.tap_t = _sk.tap * random_range(0.8, 1.2); _c.jump_pressed = true; }
                return _c;
            }
            if (_p.state != "skate") { _b.think = 0; return _c; }
            if (--_b.mood_t <= 0) { _b.mood_t = irandom_range(90, 200); _b.hurry = random(1) < _sk.tuck; }
            if (--_b.err_t <= 0) { _b.err_t = irandom_range(40, 120); _b.err = _sk.lazy + cpu_off(_sk.wide); }
            cpu_tongue(_p, _b, _c);
            if (cpu_short(_p, _b, _c)) { _b.think = 0; return _c; }

            var _sp = spot(_p.x, _p.y);
            _b.side = _sp[$ "side"] ?? (_sp.r - SKATE_MID);
            _b.off = angle_difference(_p.h, _sp.ang);
            _b.vs = _p.vx * dcos(_sp.ang) + _p.vy * dsin(_sp.ang);
            _b.vn = _p.vy * dcos(_sp.ang) - _p.vx * dsin(_sp.ang);
            _b.look_t++;
            if (--_b.think <= 0 && _p.slip_t <= 0 && _p.knock_t <= 0)
            {
                _b.think = _sk.think + irandom(3);
                cpu_look(_p, _b);
                cpu_plan(_p, _b);
            }
            var _road = cpu_road[floor(_p.p / cpu_step) mod array_length(cpu_road)], _open = _b.wants;
            // (Without snow beside the ice he keeps away from the boards.)
            var _to = clamp(_b.to + _b.err, max(_road[1] + 8, _road[3] + 17), min(_road[2] - 8, _road[4] - 17));
            // (Where the closed way begins, steering right leads into it.)
            if (_open) _to = min(_to, _road[2] - 34);
            var _turn = cpu_turn(_to, _b.side, _b.off, _b.vn, cpu_road[floor((_p.p + 45) / cpu_step) mod array_length(cpu_road)]);
            if (_turn < 0) _c.left = true;
            if (_turn > 0 && !(_open && _b.side > _road[2] - 40)) _c.right = true;
            if (_b.tuck_t > 0) { _b.tuck_t--; _c.down = true; }
            if (_p.z <= 0 && cpu_hops(_b.list, _b.look_t, ahead(_b.look_p, _p.p), _b.side, _b.vs, _b.vn, _b.lead)) { _c.jump_pressed = true; _b.lead = max(1, 5 + cpu_off(_sk.slip)); }
            return _c;
        };

        /// Which way to steer to get to _to, from _side, when he looks _off from the lane's way and slides across it at _vn: -1, 0 or 1. _road: the
        /// lane just before him (a bend carries him outwards: so he steers a bit early, but not into the boards).
        cpu_turn = function(_to, _side, _off, _vn, _road)
        {
            var _far = clamp(_to + _road[0] * 3000, _road[3] + 15, _road[4] - 15) - _side - _vn * (4 + abs(_off) * 0.25);
            return (_far > 6) ? 1 : ((_far < -6) ? -1 : 0);
        };

        /// About 0, mostly less than _by away from it, and never more than twice that.
        cpu_off = function(_by) { return (random_range(-1, 1) + random_range(-1, 1)) * _by; };

        /// If snake _pid notices _o, a thing on the ice, _much of the time: it makes up its mind once.
        cpu_sees = function(_o, _pid, _much)
        {
            if (!variable_struct_exists(_o, "seen_by")) _o.seen_by = [-1, -1];
            if (_o.seen_by[_pid] < 0) _o.seen_by[_pid] = (random(1) < _much) ? 1 : 0;
            return _o.seen_by[_pid] == 1;
        };

        /// His tongue: for cocoa, and for the other snake.
        cpu_tongue = function(_p, _b, _c)
        {
            if (_p.tow_t > 0) { _c.tongue_held = _p.tow_t < _b.hold_t; return; }
            var _ready = _p.lick_t == 0 && _p.lick_cd <= 0 && _p.knock_t <= 0 && _p.slip_t <= 0, _o = snakes[1 - _p.pid], _mug = mug_ahead(_p) < SKATE_REACH - 4;
            if (_mug && !_b.mug) _b.licks = random(1) < 0.4 + _b.skill.prize * 0.6;
            _b.mug = _mug;
            if (_mug && _b.licks && _ready) { _c.tongue = true; _c.tongue_held = true; return; }
            var _near = infinity, _s = _o.segs;
            if (_ready && _p.tired_t <= 0 && _o.state == "skate" && _o.safe_t <= 0 && _o.z <= 8 && !apart(_p, _o) && ahead(_p.p, _o.p) > 0)
                for (var _k = 0; _k < 5; _k++) if (abs(angle_difference(darctan2(_s[_k][1] - _p.y, _s[_k][0] - _p.x), _p.h)) < 55) _near = min(_near, point_distance(_p.x, _p.y, _s[_k][0], _s[_k][1]));
            var _chance = _near < SKATE_REACH - 4;
            if (_chance && !_b.chance) { _b.grabs = random(1) < _b.skill.grab; _b.react_t = _b.skill.react * random_range(0.7, 1.3); }
            _b.chance = _chance;
            if (!_chance || !_b.grabs || --_b.react_t > 0) return;
            _b.hold_t = random_range(SKATE_WRAP + SKATE_SWING + 15, SKATE_TOW);
            _b.chance = false;
            _c.tongue = true;
            _c.tongue_held = true;
        };

        /// The closed way of the Speedway: true while he's on it, or on his way into it.
        cpu_short = function(_p, _b, _c)
        {
            if (!variable_struct_exists(self, "short")) return false;
            var _in = _p.p > SHORT_P / 2, _d = _in ? 0 : ahead(short.from, _p.p);
            if (!_in && (_d < -260 || _d > 100)) { _b.wants = false; _b.cut = false; return false; }
            if (!_b.wants) { _b.wants = true; _b.cut = _d < -40 && random(1) < _b.skill.short; _b.leap = 11 + cpu_off(_b.skill.slip); }
            if (!_in && (!_b.cut || _d < -140)) return false;
            var _q = beside_short(_p.x, _p.y).q, _row = (_q < short.bars[0]) ? 0 : 1;
            if (_q > short.bars[1] + 30) return false;
            var _to = short.at[clamp(short.i1 + round((_q + 60) / 5), 0, array_length(short.at) - 1)], _turn = angle_difference(darctan2(_to.y - _p.y, _to.x - _p.x), _p.h);
            if (_turn < -5) _c.left = true;
            if (_turn > 5 || (!_in && _q < 20 && _q > -110)) { _c.right = true; _c.left = false; }
            _c.down = _b.hurry && _in && abs(_turn) < 12;
            // (How many steps it is to the next row of cones.)
            var _m = beside(_p.x, _p.y), _gap = abs(_m.side - _m.l.w / 2 - SHORT_CONES) - SHORT_NEAR, _by = abs(_p.vy * dcos(_m.l.ang) - _p.vx * dsin(_m.l.ang));
            if (_p.z <= 0 && _q > short.bars[_row] - 90 && _q < short.bars[_row] + 20 && _gap < _by * _b.leap) { _c.jump_pressed = true; _b.leap = 11 + cpu_off(_b.skill.slip); }
            return true;
        };

        // ---------- Where he goes ----------

        /// What snake _p sees on the ice before it: { d (how far along the lane, from here), side, rad, from, to (in which steps from now it is
        /// there), vd, vs (how it moves, along and across), high (so high a snake is over it; 0: no hopping over that), cost (the steps it takes;
        /// less than 0: it's good to have), snake (true: the other one) }.
        cpu_look = function(_p, _b)
        {
            _b.list = [];
            _b.look_p = _p.p;
            _b.look_t = 0;
            var _pid = _p.pid, _sk = _b.skill, _o = snakes[1 - _pid];
            for (var _i = 0; _i < array_length(holes); _i++)
            {
                // (Cracked ice breaks behind the snake that cracked it.)
                var _h = holes[_i];
                if (_h.look == 2 || (_h.look == 1 && _h.who != _pid)) cpu_note(_p, _b, _h, _h.x, _h.y, SKATE_HOLE + 5, 130, 4);
            }
            for (var _i = 0; _i < array_length(puddings); _i++)
            {
                var _h = puddings[_i], _left = SKATE_PUD_FLY - _h.fly;
                if (_left > 0 && cpu_sees(_h, _pid, _sk.dodge))
                {
                    cpu_note(_p, _b, undefined, _h.to_x, _h.to_y, SKATE_PUDDING + 16, 70, 0, _left - 12, _left + 2);
                    cpu_note(_p, _b, undefined, _h.to_x, _h.to_y, SKATE_CUSTARD + 5, 50, 1, _left, 9999);
                }
                if (_left <= 0) cpu_note(_p, _b, _h, _h.x, _h.y, SKATE_CUSTARD + 5, 50, 1);
            }
            for (var _i = 0; _i < array_length(snows); _i++)
            {
                var _h = snows[_i], _left = SKATE_BALL_FLY - _h.fly;
                if (cpu_sees(_h, _pid, _sk.dodge)) cpu_note(_p, _b, undefined, _h.to_x, _h.to_y, SKATE_PUDDING + 16, 60, 0, _left - 10, _left + 2);
            }
            for (var _i = 0; _i < array_length(piles); _i++) { var _h = piles[_i]; cpu_note(_p, _b, undefined, _h.wall_x, _h.wall_y, 50 * size, 110, 0); }
            for (var _i = 0; _i < array_length(mugs); _i++)
            {
                var _h = mugs[_i];
                if (_p.boost_t <= 0 && _p.lick_cd <= 30 && cpu_sees(_h, _pid, _sk.prize)) cpu_note(_p, _b, undefined, _h.x, _h.y, SKATE_MUG - 5, -26, 0, _h.fly, 9999);
            }
            if (wild()) cpu_note(_p, _b, undefined, machine.x, machine.y, 38, 50, 15, 0, 9999, dcos(machine.dir) * machine.pace, dsin(machine.dir) * machine.pace);
            if (variable_struct_exists(self, "giant") && giant.state == "drop" && fair_game(_pid))
            {
                // (He notices each blow of the fist, or he doesn't.)
                if (giant[$ "blow"] != giant.x) { giant.blow = giant.x; giant.seen_by = [-1, -1]; }
                var _left = GIANT_DROP - giant.t;
                if (cpu_sees(giant, _pid, _sk.dodge)) cpu_note(_p, _b, undefined, giant.x, giant.y, GIANT_FIST + 8, 180, 0, _left - 3, _left + 3);
            }
            if (_o.state != "out" && _o.p < 90000 && !apart(_p, _o)) cpu_note(_p, _b, undefined, _o.x, _o.y, SKATE_TOUCH, 12, 0, 0, 9999, _o.vx, _o.vy, true);
        };

        /// Notes one thing, at (_x, _y), moving by (_vx, _vy). _it: what he may see late.
        cpu_note = function(_p, _b, _it, _x, _y, _rad, _cost, _high, _from = 0, _to = 9999, _vx = 0, _vy = 0, _snake = false)
        {
            var _sp = spot(_x, _y);
            if (_sp.p > 90000) return;
            var _d = ahead(_p.p, _sp.p);
            if (_d < -_rad - 30 || _d > _b.skill.ahead + _rad) return;
            if (_it != undefined && _d > 75 && !cpu_sees(_it, _p.pid, 1 - _b.skill.miss)) return;
            var _bend = cpu_road[floor(_sp.p / cpu_step) mod array_length(cpu_road)][0], _side = _sp[$ "side"] ?? (_sp.r - SKATE_MID);
            array_push(_b.list, { d: _d, side: _side, rad: _rad, from: _from, to: _to, high: _high, cost: _cost, snake: _snake,
                vd: (_vx * dcos(_sp.ang) + _vy * dsin(_sp.ang)) / max(0.4, 1 - _side * _bend), vs: _vy * dcos(_sp.ang) - _vx * dsin(_sp.ang) });
        };

        /// True if something he can hop over lies in the way, no more than _lead steps ahead. (_n steps after he looked, and _d further.)
        cpu_hops = function(_list, _n, _d, _side, _vs, _vn, _lead)
        {
            for (var _i = 0; _i < array_length(_list); _i++)
            {
                var _o = _list[_i];
                if (_o.high <= 0) continue;
                var _far = _o.d + _o.vd * _n - _d, _by = _vs - _o.vd;
                if (_far < 0 || _by < 0.5) continue;
                var _in = max(0, (_far - _o.rad * 0.85) / _by);
                if (_in > _lead || _n + _in < _o.from - 8 || _n + _in > _o.to) continue;
                if (abs(_o.side + _o.vs * (_n + _in) - _side - _vn * _in) < _o.rad + 2) return true;
            }
            return false;
        };

        /// Chooses where snake _p steers now, and for how long it boosts.
        cpu_plan = function(_p, _b)
        {
            var _road = cpu_road[floor((_p.p + 60) / cpu_step) mod array_length(cpu_road)], _low = _road[1] + 13, _high = _road[2] - 13, _ways = [clamp(_b.to, _low, _high)], _all = [], _sk = _b.skill;
            for (var _i = 0; _i < 7; _i++) array_push(_ways, lerp(_low, _high, _i / 6));
            for (var _i = 0; _i < array_length(_b.list); _i++) if (_b.list[_i].cost < 0) array_push(_ways, clamp(_b.list[_i].side, _low, _high));
            // (If it's all the same, he goes on as he was.)
            for (var _i = 0; _i < array_length(_ways); _i++) array_push(_all, { to: _ways[_i], time: cpu_ride(_p, _b, _ways[_i], 0) - ((_i == 0) ? 1 : 0) });
            array_sort(_all, function(_a, _b) { return sign(_a.time - _b.time); });
            var _best = _all[0], _gap = _p.dist - snakes[1 - _p.pid].dist;
            _b.tuck_t = 0;
            if (_b.hurry && _gap < _sk.cocky && _p.boost_t <= 0) for (var _i = 0; _i < 3; _i++) for (var _k = 0; _k < 2; _k++)
            {
                var _long = (_k == 0) ? _sk.think + 2 : 999, _time = cpu_ride(_p, _b, _all[_i].to, _long);
                if (_time < _best.time) { _best = { to: _all[_i].to, time: _time }; _b.tuck_t = _long; }
            }
            _b.to = _best.to;
        };

        /// How many steps snake _p needs to the end of what it sees if it steers to _to, and boosts for the first _tuck steps, as move does it
        /// (two steps at a time); what gets in its way costs more, and what is good to have gives some back.
        cpu_ride = function(_p, _b, _to, _tuck)
        {
            var _side = _b.side, _off = _b.off, _vs = _b.vs, _vn = _b.vn, _pace = _p.pace, _z = _p.z, _vz = _p.vz, _boost = _p.boost_t;
            var _list = _b.list, _len = array_length(_list), _end = _b.skill.ahead, _at = _p.p, _many = array_length(cpu_road), _d = 0, _n = 0, _cost = 0, _had = 0;
            while (_d < _end && _n < 150)
            {
                _n += 2;
                var _road = cpu_road[floor((_at + _d) / cpu_step) mod _many], _steer = cpu_turn(_to, _side, _off, _vn, cpu_road[floor((_at + _d + 45) / cpu_step) mod _many]), _ground = _z <= 0, _tucks = _ground && _n <= _tuck;
                var _rate = ((_steer != 0) ? SKATE_TURN : SKATE_FOLLOW) * (_tucks ? 1.2 : 2) * (_ground ? 1 : 0.4), _dust = _ground && (_side < _road[1] || _side > _road[2]);
                _off += clamp(_steer * SKATE_ANGLE - _off, -_rate, _rate);
                var _max = ((_boost > 0) ? SKATE_BOOST : (_tucks ? SKATE_TUCK : SKATE_BASE)) * (_dust ? SKATE_DUST : 1);
                _pace = approach(_pace, _max, (_pace < _max) ? ((_boost > 0) ? 0.28 : (_tucks ? SKATE_KICK * 2 : 0.09)) : (_dust ? 0.2 : 0.06));
                var _grip = _ground ? 0.2256 : 0.024;
                _vs = lerp(_vs, dcos(_off) * _pace, _grip);
                _vn = lerp(_vn, dsin(_off) * _pace, _grip);
                // (The lane turns under him.)
                var _on = _vs * 2 / max(0.4, 1 - _side * _road[0]), _turn = _road[0] * _on, _was = _vs;
                _off -= radtodeg(_turn);
                _vs += _vn * _turn;
                _vn -= _was * _turn;
                _side += _vn * 2;
                _d += _on;
                _boost -= _vs * 2;
                if (!_ground)
                {
                    _z += _vz * 2 - SKATE_FALL;
                    _vz -= SKATE_FALL * 2;
                    if (_z <= 0) { _z = 0; _vz = 0; }
                }
                else if (cpu_hops(_list, _n, _d, _side, _vs, _vn, 5)) { _z = SKATE_JUMP; _vz = SKATE_JUMP - SKATE_FALL; }
                if (_side < _road[3] || _side > _road[4]) return _cost + _n + ((_pace > SKATE_CRASH) ? 90 : 60) + (_end - _d) / 4;
                for (var _i = 0; _i < _len; _i++)
                {
                    var _o = _list[_i], _dx = _o.d + _o.vd * _n - _d;
                    if (abs(_dx) > _o.rad) continue;
                    var _dy = _o.side + _o.vs * _n - _side;
                    if (_dx * _dx + _dy * _dy > _o.rad * _o.rad || _n < _o.from || _n > _o.to || (_had & (1 << _i)) != 0 || (_o.high > 0 && _z >= _o.high)) continue;
                    _had |= 1 << _i;
                    // (The other snake: he likes to run into it from the side.)
                    if (_o.snake && (_vn - _o.vs) * sign(_dy) > SKATE_HARD) _cost -= 30 * _b.skill.mean;
                    else _cost += _o.cost;
                }
            }
            // (Who is still fast at the end gets a bit further.)
            return _cost + _n + (_end - _d) / 4 - (_pace - SKATE_BASE) * 4;
        };
    }
}
