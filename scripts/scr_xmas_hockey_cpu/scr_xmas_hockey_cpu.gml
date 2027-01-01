/// HISS-MAS HOCKEY AGAINST THE COMPUTER: the hockey match (scr_xmas_hockey) with Ari (see scr_xmas_cpu) as player 2.
///
/// xmas_hockey_cpu_join puts him into an ordinary match. Only player 2's keys come from cpu_decide(), which each step looks at the
/// rink as a player would and says what it presses:
///  - every few steps he decides where he wants to be (cpu_plan): at a place to shoot from, where a loose puck will be, or between
///    the rival and his own goal; and tries out in his head which of the eight ways he can press gets him there best (cpu_way),
///    round the goals, the Bumbles and the rival, and not for long through the rival's crease.
///  - near enough to the goal he holds his shot, and lets go with Up or Down for the corner that is farther from the goalkeeper (cpu_shot).
///  - he hits the puck off the rival's stick, and dashes into the rival, if he gets the chance, and takes it (cpu_fight).
/// When the puck changes hands he needs a moment to see it, as a player does.

/// How good he is: easy, normal and hard.
function xmas_hockey_cpu_skills()
{
    static _all =
    [
        // think: steps between two decisions; slow: steps until he sees that the puck has changed hands; slip: how far off he goes to a
        // place; lazy: how much of the time he just glides; range: from how far he shoots; power: steps he holds a shot; blind: how many
        // shots he only aims at the middle; steal and dash: how many chances he takes to hit the puck away, and to knock the rival over;
        // react: steps he needs for either (and twice as many from getting the puck to a shot); care: how well he keeps away from the Bumbles, the crease and, with the puck, the rival.
        { think: 28, slow: 50, slip: 48, lazy: 0.45, range: 280, power: 15, blind: 0.75, steal: 0.15, dash: 0.04, react: 34, care: 0.35 },
        { think: 20, slow: 34, slip: 34, lazy: 0.28, range: 310, power: 21, blind: 0.55, steal: 0.3,  dash: 0.14, react: 24, care: 0.55 },
        { think: 13, slow: 20, slip: 18, lazy: 0.1,  range: 340, power: 30, blind: 0.3,  steal: 0.6,  dash: 0.4,  react: 15, care: 0.8 },
    ];
    return _all;
}

/// Puts Ari into the match _game, as player 2. _level: how good he is (1 to 3).
function xmas_hockey_cpu_join(_game, _level)
{
    with (_game)
    {
        minds = [];             // what each snake has in mind, if the computer plays it
        for (var _i = 0; _i < 2; _i++) array_push(minds,
        {
            skill: xmas_hockey_cpu_skills()[_level - 1],
            think: 0,                           // steps until he decides again
            to_x: 0, to_y: 0, way: -1,          // where he wants to be, and which way he presses for it (-1: none)
            err_x: 0, err_y: 0, err_t: 0,       // how far off he is with that, and for how many steps
            had: "", slow_t: 0,                 // who had the puck when he last looked, and steps until he sees that it's another one
            rest_t: 0, mood_t: 60,              // steps he still glides, and until he may do it again
            power: 30, corner: 0, shot_t: 0,    // steps he holds this shot, and where he aims it (-1, 0, 1); steps until he may think of a shot
            hits: false, hit_t: 0, near: false, // the rival's puck in reach: if he goes for it, after how many steps
            rams: false, ram_t: 0, line: false, // the rival in the way of a dash: the same
            blind: [false, false, false, false], blind_t: 0,        // the Bumbles he doesn't think of, and for how many steps
        });

        // (All the supporters are for the player. Nobody has ever cheered for Ari.)
        var _fans = [seats, foot, near];
        for (var _k = 0; _k < 3; _k++) for (var _i = 0; _i < array_length(_fans[_k]); _i++) _fans[_k][_i].who = snakes[0].who;

        controls = function(_p) { return (_p.pid == 0) ? xmas_hockey_controls(0, 1) : cpu_decide(_p); };
        key_set = function(_pid) { return (_pid == 0) ? "p1" : ""; };
        label = function(_pid) { return (_pid == 0) ? "YOU" : "CPU"; };
        tally = function() { return xmas_cpu_score(); };
        match_finish = finish;
        finish = function(_who) { match_finish(_who); if (_who < 2) obj_game.xmas.cpu_won[_who]++; };

        // He has words of his own.
        match_tell = tell;
        tell = function(_p, _text, _col = c_white, _time = 60)
        {
            static _words =
            {
                go: ["MINE!", "HAND IT OVER!", "GIVE IT!"],
                // (Short ones: the other snake says something too, close by.)
                gear: ["PFFF!", "UGH!"],
                stick: ["POINTY!", "HEH HEH!"],
                hey: ["THIEF!", "GIVE THAT BACK!", "REFEREE!"],
                bonk: ["ARI-VEDERCI!", "OOPS. NOT SORRY!", "HISS HISS!"],
                goal: ["TOO EASY!", "HISS HISS HISS!", "BOO ME NOW!"],
                thanks: ["HOW KIND OF YOU!", "GOOD BOY!"],
                own: ["THE ICE IS CROOKED!", "I MEANT TO DO THAT!"],
                no: ["THAT WAS OFFSIDE!", "WAKE UP, KRAMPUS!", "CHEATER!"],
                cold: ["MY GOATEE FROZE!", "C-C-COLD!"],
                hug: ["GET IT OFF ME!", "I HATE HUGS!", "NOT THE FACE!"],
            };
            var _key = "";
            if (_p.pid == 1) switch (_text)
            {
                case "GO!": _key = "go"; break;
                case "OOF!": _key = "gear"; break;
                case "GOT IT!": _key = "stick"; break;
                case "HEY!": _key = "hey"; break;
                case "BONK!": _key = "bonk"; break;
                case "GOOOAL!": case "SSSCORE!": case "HISS-TORIC!": _key = "goal"; break;
                case "THANK YOU!": _key = "thanks"; break;
                case "OOPS! OWN GOAL!": _key = "own"; break;
                case "NOOO!": _key = "no"; break;
                case "BRRR!": _key = "cold"; break;
                case "NOT NOW!": case "LET GO!": case "SO... FLUFFY!": case "MMMPF!": _key = "hug"; break;
            }
            if (_key != "") { var _list = _words[$ _key]; _text = _list[irandom(array_length(_list) - 1)]; if (_key != "gear") _time = max(_time, 70); }
            match_tell(_p, _text, _col, _time);
        };

        // ---------- What he presses ----------

        /// The keys snake _p presses in this step.
        cpu_decide = function(_p)
        {
            var _c = { left: false, right: false, up: false, down: false, dash: false, tongue: false, tongue_held: false, skip: false };
            if (phase != "go" || winner >= 0) return _c;
            var _b = minds[_p.pid], _sk = _b.skill;
            if (stop_t > 0)
            {
                // (After a goal of his own he skates in circles.)
                _b.think = 0;
                _b.had = "";
                if (scorer == _p.pid) cpu_press(_c, t * 5);
                return _c;
            }
            if (_p.knock_t > 0 || _p.hug_t > 0 || _p.ice_t > 0) { _b.think = 0; _b.near = false; _b.line = false; return _c; }

            // Who has the puck? He sees a change a bit later; that he has got it himself he feels at once.
            var _mine = has_puck(_p), _now = puck.state + ((puck.state == "free") ? "" : string(puck.who));
            if (_now != _b.had) { _b.had = _now; _b.slow_t = _mine ? _sk.slow / 3 : _sk.slow * random_range(0.6, 1.3); if (_mine) { _b.think = 0; _b.shot_t = _sk.react * 2; } }
            if (--_b.err_t <= 0) { _b.err_t = irandom_range(40, 100); _b.err_x = cpu_off(_sk.slip); _b.err_y = cpu_off(_sk.slip); }
            if (--_b.blind_t <= 0) { _b.blind_t = irandom_range(200, 400); for (var _i = 0; _i < 4; _i++) _b.blind[_i] = random(1) > _sk.care; }
            if (--_b.mood_t <= 0) { _b.mood_t = irandom_range(70, 140); _b.rest_t = _b.mood_t * _sk.lazy * random_range(0.5, 1.5); }

            if (--_b.slow_t <= 0 && --_b.think <= 0)
            {
                _b.think = _sk.think + irandom(3);
                cpu_plan(_p, _b);
                _b.way = cpu_way(_p, _b);
            }
            if (_b.rest_t > 0) _b.rest_t--;
            if (_b.way >= 0 && (_b.rest_t <= 0 || _p.charge > 0)) cpu_press(_c, _b.way);
            if (_mine) cpu_shot(_p, _b, _c); else cpu_fight(_p, _b, _c);
            return _c;
        };

        /// Presses the keys for the way _way (of eight).
        cpu_press = function(_c, _way)
        {
            var _x = dcos(_way), _y = dsin(_way);
            _c.left = _x < -0.38;
            _c.right = _x > 0.38;
            _c.up = _y < -0.38;
            _c.down = _y > 0.38;
        };

        /// About 0, mostly less than _by away from it, and never more than twice that.
        cpu_off = function(_by) { return (random_range(-1, 1) + random_range(-1, 1)) * _by; };

        /// With the puck: he shoots.
        cpu_shot = function(_p, _b, _c)
        {
            var _k = 1 - _p.pid * 2, _sk = _b.skill, _far = HOCKEY_GOAL - _p.x * _k, _o = snakes[1 - _p.pid], _by = point_distance(_p.x, _p.y, _o.x, _o.y);
            var _looks = abs(angle_difference(darctan2(-_p.y, _k * HOCKEY_GOAL - _p.x), _p.h)) < 50;
            if (_p.charge <= 0)
            {
                if (--_b.shot_t > 0 || !_looks || _far > _sk.range || _far < 90) return;
                _b.power = _sk.power * random_range(0.75, 1.2);
                _c.tongue = true;
                _c.tongue_held = true;
                return;
            }
            // (Let go: when it's hard enough, before the crease, or when the rival is there.)
            var _hurry = _far < HOCKEY_CREASE + 22 || (_by < 62 && _p.charge > 8 && _sk.care > 0.5);
            if (_p.charge < _b.power && !_hurry || (!_looks && _p.charge < 90)) { _c.tongue_held = true; return; }
            var _g = keepers[1 - _p.pid], _side = (abs(_g.y) < 8) ? choose(-1, 1) : -sign(_g.y);
            if (random(1) < _sk.blind) _side = choose(0, 0, -1, 1);
            _c.left = _k < 0;
            _c.right = _k > 0;
            _c.up = _side < 0;
            _c.down = _side > 0;
            _b.shot_t = 30;
        };

        /// Without it: he hits it off the rival's stick (or away from a Bumble), or dashes into the rival.
        cpu_fight = function(_p, _b, _c)
        {
            var _sk = _b.skill, _o = snakes[1 - _p.pid], _u = puck, _bl = blade(_p);
            var _near = (has_puck(_o) || _u.state == "bumble") && min(point_distance(_p.x, _p.y, _u.x, _u.y), point_distance(_bl[0], _bl[1], _u.x, _u.y) + 6) < 46;
            if (_near && !_b.near) { _b.hits = random(1) < _sk.steal; _b.hit_t = _sk.react * random_range(0.7, 1.4); }
            _b.near = _near;
            if (_near && --_b.hit_t <= 0)
            {
                // (If he lets a chance go by, he thinks again a bit later.)
                if (_b.hits && _p.swing_t <= 0) _c.tongue = true;
                _b.hits = random(1) < _sk.steal;
                _b.hit_t = _sk.react * 2 + 20;
            }
            var _d = point_distance(_p.x, _p.y, _o.x, _o.y), _n = _d / HOCKEY_DASH, _way = darctan2(_o.y + _o.vy * _n - _p.y, _o.x + _o.vx * _n - _p.x);
            var _line = _p.dash_cd <= 0 && _d > 38 && _d < 125 && _o.knock_t <= 0 && _o.hug_t <= 0 && abs(angle_difference(_way, _p.h)) < 16 && (has_puck(_o) || (_u.state == "free" && point_distance(_o.x, _o.y, _u.x, _u.y) < 90));
            if (_line && !_b.line) { _b.rams = random(1) < _sk.dash; _b.ram_t = _sk.react * random_range(0.5, 1); }
            _b.line = _line;
            if (_line && _b.rams && --_b.ram_t <= 0) _c.dash = true;
        };

        // ---------- Where he goes ----------

        /// Where the loose puck can be had by snake _p, soonest: { x, y, n (in how many steps) }.
        cpu_meet = function(_p)
        {
            var _o = { x: puck.x, y: puck.y, vx: puck.vx, vy: puck.vy }, _n = 0;
            while (_n < 150)
            {
                if (point_distance(_p.x, _p.y, _o.x, _o.y) - 24 <= max(0, _n - 6) * HOCKEY_SPEED) break;
                _n += 3;
                _o.x += _o.vx * 3;
                _o.y += _o.vy * 3;
                keep_in(_o, 9, 0.75);
                _o.vx *= 0.956;
                _o.vy *= 0.956;
            }
            return { x: _o.x, y: _o.y, n: _n };
        };

        /// Decides where snake _p wants to be.
        cpu_plan = function(_p, _b)
        {
            var _k = 1 - _p.pid * 2, _u = puck, _o = snakes[1 - _p.pid], _sk = _b.skill, _x = 0, _y = 0, _home = -_k * HOCKEY_GOAL, _ring = HOCKEY_CREASE + 45;
            if (has_puck(_p))
            {
                // To a place to shoot from: at the side where the rival isn't.
                var _far = HOCKEY_GOAL - _p.x * _k, _best = infinity;
                _x = _k * (HOCKEY_GOAL - ((_far < _ring) ? _ring + 50 : _ring));
                for (var _i = -1; _i <= 1; _i++)
                {
                    var _ty = _i * 105, _cost = point_distance(_p.x, _p.y, _x, _ty) - min(150, abs(_o.y - lerp(_p.y, _ty, 0.6)) + max(0, (_p.x - _o.x) * _k)) * _sk.care;
                    if (_cost < _best) { _best = _cost; _y = _ty; }
                }
                // (While he holds the shot he goes on towards the goal.)
                if (_p.charge > 0) { _x = _k * HOCKEY_GOAL; _y = clamp(_p.y * 0.6, -60, 60); }
            }
            else if (_u.state == "free")
            {
                var _me = cpu_meet(_p), _he = (_o.knock_t > 0 || _o.hug_t > 0 || _o.ice_t > 0) ? 999 : cpu_meet(_o).n;
                _x = _me.x;
                _y = _me.y;
                // (The rival is there much sooner, and nearer to this goal: back.)
                if (_he + 25 < _me.n && _x * _k < 60) { _x = lerp(_x, _home, 0.45); _y *= 0.55; }
                // (A puck in the rival's crease is his goalkeeper's. He waits for it outside.)
                else if (point_distance(_x, _y, -_home, 0) < HOCKEY_CREASE && _x * _k < HOCKEY_GOAL && _me.n > 12 && random(1) < _sk.care)
                {
                    var _a = darctan2(_y, _x + _home);
                    _x = -_home + dcos(_a) * _ring;
                    _y = dsin(_a) * _ring;
                }
            }
            else if (_u.state == "snake")
            {
                // The rival has it: he gets between it and his goal, and from there at it.
                var _n = min(30, point_distance(_p.x, _p.y, _u.x, _u.y) / HOCKEY_SPEED * 0.6), _ux = _u.x + _o.vx * _n, _uy = _u.y + _o.vy * _n;
                var _behind = (_p.x - _u.x) * _k > 10, _q = _behind ? 0.45 : 0.08;
                _x = lerp(_ux, _home, _q);
                _y = lerp(_uy, 0, _q);
            }
            else if (_u.state == "keeper")
            {
                // His own goalkeeper passes to him; the other one's pass he tries to cut off.
                if (_u.who == _p.pid) { _x = _home + _k * 260; _y = (_o.y > 0) ? -90 : 90; }
                else { _x = -_home - _k * (_ring + 40); _y = lerp(_u.y, _o.y, 0.5); }
            }
            else if (_u.state == "bumble") { var _m = bumbles[_u.who]; _x = _m.x + dcos(_m.h) * 30; _y = _m.y + dsin(_m.h) * 30; }
            // (From near he isn't so far off.)
            var _off = clamp(point_distance(_p.x, _p.y, _x, _y) / 120, 0.25, 1);
            _b.to_x = _x + _b.err_x * _off;
            _b.to_y = _y + _b.err_y * _off;
        };

        /// The place to go to first on the way from (_x1, _y1) to (_x2, _y2), if a goal is between them: [x, y].
        cpu_round = function(_x1, _y1, _x2, _y2)
        {
            for (var _s = -1; _s <= 1; _s += 2)
            {
                var _in = HOCKEY_GOAL - 14, _out = HOCKEY_GOAL + HOCKEY_DEEP + 14, _high = HOCKEY_MOUTH + 14;
                if (!cpu_cuts(_x1 * _s, _y1, _x2 * _s, _y2, _in, _out, _high)) continue;
                var _best = infinity, _to = [_x2, _y2];
                for (var _i = 0; _i < 4; _i++)
                {
                    var _cx = (_i < 2) ? _in - 12 : _out + 6, _cy = ((_i mod 2 == 0) ? -1 : 1) * (_high + 14);
                    if (cpu_cuts(_x1 * _s, _y1, _cx, _cy, _in, _out, _high)) continue;
                    var _d = point_distance(_x1 * _s, _y1, _cx, _cy) + point_distance(_cx, _cy, _x2 * _s, _y2);
                    // (Already there: on to the next corner.)
                    if (point_distance(_x1 * _s, _y1, _cx, _cy) < 16) continue;
                    if (_d < _best) { _best = _d; _to = [_cx * _s, _cy]; }
                }
                return _to;
            }
            return [_x2, _y2];
        };

        /// True if the way from (_x1, _y1) to (_x2, _y2) leads through the box from _in to _out, _high to both sides.
        cpu_cuts = function(_x1, _y1, _x2, _y2, _in, _out, _high)
        {
            if (max(_x1, _x2) < _in) return false;
            for (var _i = 0; _i <= 12; _i++)
            {
                var _x = lerp(_x1, _x2, _i / 12), _y = lerp(_y1, _y2, _i / 12);
                if (_x > _in && _x < _out && abs(_y) < _high) return true;
            }
            return false;
        };

        /// Which of the eight ways gets snake _p best to where it wants to be (-1: none, it's there): it tries each out for half a second.
        cpu_way = function(_p, _b)
        {
            var _to = cpu_round(_p.x, _p.y, _b.to_x, _b.to_y), _tx = _to[0], _ty = _to[1], _laden = has_puck(_p), _o = snakes[1 - _p.pid], _k = 1 - _p.pid * 2, _care = _b.skill.care;
            if (point_distance(_p.x, _p.y, _tx, _ty) < 12) return -1;
            var _v = (_p.charge > 0) ? HOCKEY_AIMING : (_laden ? HOCKEY_LADEN : HOCKEY_SPEED), _best = infinity, _way = -1, _f = { x: 0, y: 0, vx: 0, vy: 0 };
            // (Where the rival's goalkeeper can freeze him, and the Bumbles who would come.)
            var _g = keepers[1 - _p.pid], _cold = _g.freeze_cd < 50 || _g.chill_t > 0, _hugs = [];
            if (_p.shy_t < 20) for (var _i = 0; _i < array_length(bumbles); _i++) { var _m = bumbles[_i]; if (!_b.blind[_i] && ((_m.state == "idle" && _m.cd < 20) || (_m.state == "chase" && _m.p == _p.pid))) array_push(_hugs, _m); }
            for (var _i = 0; _i < 8; _i++)
            {
                var _a = _i * 45, _wx = dcos(_a) * _v, _wy = dsin(_a) * _v, _x = _p.x, _y = _p.y, _vx = _p.vx, _vy = _p.vy, _cost = 0, _near = infinity, _had = 0;
                for (var _n = 3; _n <= 30; _n += 3)
                {
                    _vx = lerp(_vx, _wx, 0.234);
                    _vy = lerp(_vy, _wy, 0.234);
                    _x += _vx * 3;
                    _y += _vy * 3;
                    _near = min(_near, point_distance(_x, _y, _tx, _ty) + _n * 2);
                    if ((_had & 1) == 0 && fence(_x, _y, 18).d > 0) { _had |= 1; _cost += 50; }
                    if ((_had & 2) == 0 && abs(_x) > HOCKEY_GOAL - 12 && abs(_x) < HOCKEY_GOAL + HOCKEY_DEEP + 12 && abs(_y) < HOCKEY_MOUTH + 12) { _had |= 2; _cost += 60; }
                    if (_cold && point_distance(_x * _k, _y, HOCKEY_GOAL, 0) < HOCKEY_CREASE) _cost += 9 * _care;
                    if (_laden && (_had & 4) == 0 && point_distance(_x, _y, _o.x + _o.vx * _n, _o.y + _o.vy * _n) < 62) { _had |= 4; _cost += 90 * _care; }
                    if ((_had & 8) == 0) for (var _j = 0; _j < array_length(_hugs); _j++) if (point_distance(_x, _y, _hugs[_j].x, _hugs[_j].y) < HOCKEY_NEAR + 4) { _had |= 8; _cost += 130; break; }
                    for (var _j = 0; _j < array_length(walls); _j++) if ((_had & 16) == 0 && abs(_x - walls[_j].x) < 24 && abs(_y - walls[_j].y) < HOCKEY_WALL + 10) { _had |= 16; _cost += 50; }
                }
                // (If it's all the same he goes on as he was.)
                _cost += _near - ((_a == _b.way) ? 4 : 0);
                if (_cost < _best) { _best = _cost; _way = _a; }
            }
            return _way;
        };
    }
}
