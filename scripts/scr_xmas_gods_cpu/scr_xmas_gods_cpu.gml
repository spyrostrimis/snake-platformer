/// GODS REST YE MERRY AGAINST THE COMPUTER: the temple heist (scr_xmas_gods) with Ari (see scr_xmas_cpu) as player 2.
///
/// xmas_gods_cpu_join puts him into an ordinary heist. Only player 2's keys come from cpu_decide(), which each step looks at his
/// side as a player would and says what it presses:
///  - a plan (cpu_plan): home with what's in his sack, to a diamond that lies there, or to a platform by the column; and from which
///    platform to which that goes. He knows no more of a platform than is seen: that it's about to fall only once it shakes, and
///    in the dark only those near him.
///  - the next jump (cpu_go): he tries it out in his head first (cpu_try, which moves as HissGods' move does), with the platforms
///    gliding on meanwhile. In the air he steers to where he wants to land (cpu_fall), and looks for another place if that fails.
///  - by the column (cpu_gem): once the god sleeps he jumps so that his tongue meets its gem on the way (cpu_tongue).
///  - a breath of magic he parries, if he sees it (cpu_parry), and what furious gods send he gets out of the way of (cpu_dodge).
/// How far things are is counted in d here, from his own edge of the screen, as in HissGods: so right is always the way to the column.

/// How good he is: easy, normal and hard.
function xmas_gods_cpu_skills()
{
    static _all =
    [
        // react: steps until he sees something new; think: steps between two plans; settle: steps he stands before a jump (under 10 he also
        // jumps as he runs); slip: how far off he lands; off: how many steps too early or too late his tongue comes; hasty: how often he
        // tries a god that is only half asleep; parry: how many breaths of magic he parries; dodge: how much of the time he
        // minds what furious gods do, and see: how many steps ahead; save: how often he finds another place when he falls;
        // rest: steps he rests after he has brought something home (from, to); yawn: how many gods he lets sleep, as they make him sleepy too.
        { react: 60, think: 32, settle: 18, slip: 16, off: 6, hasty: 0.5,  parry: 0.12, dodge: 0.4,  see: 20, save: 0.3,  rest: [60, 140], yawn: 0.6 },
        { react: 38, think: 24, settle: 9,  slip: 11, off: 4, hasty: 0.25, parry: 0.3,  dodge: 0.65, see: 26, save: 0.55, rest: [30, 90],  yawn: 0.38 },
        { react: 24, think: 16, settle: 4,  slip: 6,  off: 2, hasty: 0.08, parry: 0.55, dodge: 0.85, see: 34, save: 0.8,  rest: [10, 40],  yawn: 0.22 },
    ];
    return _all;
}

/// Puts Ari into the heist _game, as player 2. _level: how good he is (1 to 3).
function xmas_gods_cpu_join(_game, _level)
{
    with (_game)
    {
        minds = [];             // what each snake has in mind, if the computer plays it
        for (var _i = 0; _i < 2; _i++) array_push(minds,
        {
            skill: xmas_gods_cpu_skills()[_level - 1],
            think: 0,                           // steps until he plans again
            goal: undefined,                    // { kind (home, thing, perch, stay), on (the platform), thing }
            path: [], at: 0,                    // the platforms that lead there, and which of them is next
            aim: undefined, off: 0,             // in the air: the platform he steers to, and how far from its middle
            top: 0,                             // after a cookie: how high he goes
            rest: 0, still: 0, wait: 0, fail: 0,        // steps he still rests; stands before a jump; waits for a danger to go; and couldn't do what he wanted
            run: 0,                             // steps he still goes back for a run-up
            minding: true, mind_t: 0,           // whether he minds what furious gods do, and until when
            dodge_t: 0, dodge_d: 0,             // steps he still gets out of the way, and to where
            saves: true,                        // whether he finds another place to land, this time
            god: -1, state: "", state_t: 0,     // the god on his side and what it does, as he last saw it, and for how many steps
            hasty: false,                       // whether he tries it half asleep
            yawns: false,                       // whether he lets this one sleep
            late: 0,                            // how many steps too late his tongue comes this time
        });

        controls = function(_p) { return (_p.pid == 0) ? read_controls(0, 1) : cpu_decide(_p); };
        key_set = function(_p) { return (_p.pid == 0) ? "p1" : ""; };
        label = function(_pid) { return (_pid == 0) ? "YOU" : "CPU"; };
        award = function(_who) { obj_game.xmas.cpu_won[winner]++; };
        tally = function() { return xmas_cpu_score(); };

        // He has words of his own.
        gods_tell = tell;
        tell = function(_p, _text, _col = c_white, _time = 60)
        {
            static _words =
            {
                go: ["I LOVE HEISTS!", "FINDERS KEEPERS!", "SSSTEALING TIME!"],
                hit: ["SWEET DREAMS!", "THANKS, SLEEPYHEAD!", "MINE!"],
                awake: ["OOPS, SORRY!", "GO BACK TO SLEEP!", "I WAS ONLY LOOKING!"],
                send: ["ARI-VEDERCI!", "FOR YOU, COUSIN!"],
                no: ["RETURN TO SENDER!", "NOT TODAY!"],
                blow: ["RUDE!", "HEY!", "MY HAT!"],
                fall: ["WHO MOVED THAT?", "I MEANT TO DO THAT!", "AAAH!"],
                gone: ["MY DIAMONDS!", "THAT'S NOT FAIR!", "I'M TELLING GRANDMA!"],
                one: ["SAY GOODBYE!", "ONE MORE, LITTLE SNAKE!"],
                lost: ["IMPOSSIBLE!", "UH-OH!", "NOOO!"],
                won: ["ALL MINE!", "HISS HISS HISS!", "TOO EASY!"],
            };
            var _key = "";
            if (_p.pid == 1) switch (_text)
            {
                case "GO!": _key = "go"; break;
                case "BULLSEYE!": _key = "hit"; break;
                case "IT'S AWAKE!": case "NOT YET!": _key = "awake"; break;
                case "SPECIAL DELIVERY!": _key = "send"; break;
                case "NO, THANK YOU!": _key = "no"; break;
                case "BRRR!": case "PRICKLY!": case "HOT! HOT!": _key = "blow"; break;
                case "STARSTRUCK!": case "WHOOPS!": case "FROZEN SOLID!": case "ALL TANGLED UP!": case "WELL DONE!": _key = "fall"; break;
                case "THE DIAMOND IS GONE!": case "THE DIAMONDS ARE GONE!": _key = "gone"; break;
                case "ONE MORE!": _key = "one"; break;
                case "UH-OH!": _key = "lost"; break;
                case "WON": _key = "won"; break;
            }
            if (_key != "") { var _list = _words[$ _key]; _text = _list[irandom(array_length(_list) - 1)]; _time = max(_time, 70); }
            gods_tell(_p, _text, _col, _time);
        };
        gods_won = won;
        won = function(_p) { gods_won(_p); if (_p.pid == 1) tell(_p, "WON", obj_game.xmas.snakes[ARI].colour, 150); };

        // ---------- Trying things out in his head ----------

        /// Where platform _l will be in _k steps.
        cpu_plat_d = function(_l, _k) { return (_l.kind == "glide" && _l.sway > 0) ? _l.home_d + _l.sway * sin(max(0, _l.age + _k - GODS_PLAT_POP) * _l.pace) : _l.d; };
        cpu_plat_y = function(_l, _k) { return (_l.kind == "lift" && _l.sway > 0) ? _l.home_y + _l.sway * sin(max(0, _l.age + _k - GODS_PLAT_POP) * _l.pace) : _l.y; };

        /// Which way to press to get from _d to _aim and stop there, at the speed _vd.
        cpu_steer = function(_d, _vd, _aim)
        {
            var _want = clamp((_aim - _d) * 0.13, -3.3, 3.3) - _vd;
            return (abs(_want) < 0.25) ? 0 : sign(_want);
        };

        /// How high snake _p lets a cookie take it on its way to platform _l.
        cpu_top = function(_p, _l) { return min(_l.y - 34, _p.y - 90); };

        /// What he lands on in _k steps, on his way down from _from to _to; undefined if nothing.
        cpu_land = function(_pid, _d, _from, _to, _k)
        {
            if (_d - 9 < GODS_HOME && _from <= GODS_FLOOR + 0.5 && _to >= GODS_FLOOR) return ledge;
            for (var _i = 0; _i < array_length(plats); _i++)
            {
                var _l = plats[_i];
                if (_l.pid != _pid || _l.age + _k < GODS_PLAT_POP || (shaking(_l) && _l.age + _k >= _l.life)) continue;
                var _y = cpu_plat_y(_l, _k);
                if (_from <= _y + 1.5 && _to >= _y && abs(_d - cpu_plat_d(_l, _k)) < _l.half + 7) return _l;
            }
            return undefined;
        };

        /// What comes of it if snake _p at (_d, _y), at the speed (_vd, _vy), steers to platform _aim (_off from its middle): _mode "jump", "drop" (through its
        /// platform) or "air" (it's in the air already). _top: how high it goes with a cookie; _foe: to look out for dangers; _gem: for the god's gem.
        /// on: what it lands on (undefined: nothing), t: after how many steps, hurt: if something gets it, got: after how many steps its tongue would be at the gem (0: never).
        cpu_try = function(_p, _d, _y, _vd, _vy, _mode, _aim, _off, _top, _foe, _gem = false)
        {
            var _r = { on: undefined, t: 0, hurt: false, got: 0 };
            var _lift = (_mode == "jump") ? _p.high_t > 0 : (_mode == "air" && _p.lift), _reach = cpu_reach(_p), _pid = _p.pid;
            var _acc = (_mode == "air") ? 0.245 : ((ice_t[_pid] > 0 && _p.on != ledge) ? 0.13 : 0.35);
            if (_mode == "jump") _vy = -11.4;
            if (_mode == "drop") _y += 2;
            for (var _k = 1; _k <= 170; _k++)
            {
                _vd = clamp(_vd + cpu_steer(_d, _vd, cpu_plat_d(_aim, _k + 10) + _off) * _acc, -3.3, 3.3);
                _acc = 0.245;
                if (_lift && (_y <= _top || _vy >= 0)) { _lift = false; _vy = max(_vy, -2); }
                _vy = min(_vy + (_lift ? SNOW_LIFT : 0.45), 9);
                _d = clamp(_d + _vd, 12, GODS_NEAR);
                var _feet = _y + 12;
                _y += _vy;
                if (_y < 18) { _y = 18; _vy = max(_vy, 0); _lift = false; }
                if (_vy >= 0 && (_mode != "drop" || _k > 1))
                {
                    _r.on = cpu_land(_pid, _d, _feet, _y + 12, _k);
                    if (!is_undefined(_r.on)) { _r.t = _k; if (_r.on.fire > 0 && _r.on.fire - _k < GODS_BURN) _r.hurt = true; return _r; }
                }
                if (_y > GODS_H + 30) return _r;
                if (_foe && _k mod 2 == 0 && cpu_foe(_pid, _d, _y, _k)) _r.hurt = true;
                if (_gem && _r.got == 0 && _k > 8 && _d >= _reach && abs(_y + 6 - cpu_gem_y(_k)) < 8) _r.got = _k;
            }
            return _r;
        };

        /// How near to the column he has to be for the gem, and where that will be in _k steps.
        cpu_reach = function(_p) { return 479 - ((_p.long_t > 20) ? PEPPER_REACH : GODS_TONGUE); };
        cpu_gem_y = function(_k) { return lerp(GODS_LOW, GODS_HIGH, 0.5 - 0.5 * dcos(ride + ride_pace() * _k)) - GODS_GEM_Y; };

        /// True if something that kills will be at (_d, _y) on his side in _k steps, as far as he can tell. (Not the breath of magic.)
        cpu_foe = function(_pid, _d, _y, _k)
        {
            for (var _i = 0; _i < array_length(magic); _i++)
            {
                var _m = magic[_i], _n = _k - _m.wait;
                if (_m.pid != _pid || _m.kind == "breath" || _n < 0) continue;
                if (point_distance(from_side(_pid, _m.x + _m.vx * _n), _m.y + _m.vy * _n, _d, _y - 3) < 27) return true;
            }
            for (var _i = 0; _i < array_length(vines); _i++)
            {
                var _v = vines[_i];
                // (How high it will get isn't seen before it's there.)
                if (_v.pid == _pid && abs(from_side(_pid, _v.x) - _d) < 28 && _v.t + _k > GODS_VINE_WARN && _v.t + _k < GODS_VINE_WARN + GODS_VINE_STAY && _y + 14 > ((_v.t < GODS_VINE_WARN) ? 230 : _v.high)) return true;
            }
            for (var _i = 0; _i < array_length(plats); _i++)
            {
                var _l = plats[_i], _n = _l.fire - _k;
                if (_l.pid == _pid && _l.fire > 0 && _n <= GODS_BURN && _n > GODS_BURN - GODS_BEAM && _y < _l.y && abs(_d - _l.d) < min(_l.half, 44) + 12) return true;
            }
            return false;
        };

        // ---------- What he does ----------

        /// The keys snake _p presses in this step.
        cpu_decide = function(_p)
        {
            var _c = { left: false, right: false, down: false, jump_pressed: false, jump_held: false, tongue: false, parry: false };
            if (phase != "go" || winner >= 0) return _c;
            var _b = minds[_p.pid], _sk = _b.skill;
            _c.jump_held = !_p.lift || _p.y > _b.top;
            if (--_b.mind_t <= 0) { _b.mind_t = irandom_range(80, 160); _b.minding = random(1) < _sk.dodge; }

            // The god on his side: what does it do, and for how long already?
            var _god = (turn_t > 0) ? -1 : god_of(_p.pid), _state = (_god < 0) ? "turn" : gods[_god].state;
            if (_god != _b.god) _b.yawns = random(1) < _sk.yawn;
            if (_god != _b.god || _state != _b.state) { _b.god = _god; _b.state = _state; _b.state_t = 0; _b.hasty = random(1) < _sk.hasty; }
            if (++_b.state_t == 50 && _state == "sleep" && _b.yawns && _p.note_t == 0) tell(_p, "YAAAWN!", obj_game.xmas.snakes[ARI].colour, 90);

            if (_p.out_t > 0 || _p.blown_t > 0)
            {
                _b.goal = undefined;
                _b.aim = undefined;
                _b.dodge_t = 0;
                _b.think = _sk.react / 3;
                _b.saves = random(1) < _sk.save;
                return _c;
            }
            if (_p.parry_t > 0) return _c;
            var _dir = cpu_parry(_p, _b);
            if (_dir != 0) _c.parry = true;
            else
            {
                _dir = _p.ground ? cpu_go(_p, _b, _c) : cpu_fall(_p, _b);
                _dir = cpu_tongue(_p, _b, _c, _dir);
            }
            _c.left = _dir * _p.side < 0;
            _c.right = _dir * _p.side > 0;
            return _c;
        };

        /// True if he can see platform _l, and it's no risk to go there.
        cpu_good = function(_p, _l)
        {
            if (_l == ledge) return true;
            if (_l.pid != _p.pid || shaking(_l) || _l.fire > 0 || (_l[$ "no_t"] ?? 0) > t) return false;
            if (dark_t[_p.pid] <= 30 || point_distance(_l.d, _l.y, from_side(_p.pid, _p.x), _p.y) < 150 + _l.half) return true;
            for (var _i = 0; _i < array_length(things); _i++) if (things[_i].pid == _p.pid && things[_i].state == "rest" && things[_i].on == _l) return true;
            return false;
        };

        /// Decides what snake _p goes for, and over which platforms.
        cpu_plan = function(_p, _b)
        {
            var _sk = _b.skill, _from = _p.on, _all = [_from], _d0 = from_side(_p.pid, _p.x);
            if (_from != ledge) array_push(_all, ledge);
            for (var _i = 0; _i < array_length(plats); _i++) if (plats[_i] != _from && cpu_good(_p, plats[_i])) array_push(_all, plats[_i]);

            // How long it takes to each, and the one before it on the way.
            var _n = array_length(_all), _dist = array_create(_n, 100000), _via = array_create(_n, -1), _done = array_create(_n, false);
            _dist[0] = 0;
            repeat (_n)
            {
                var _at = -1, _least = 100000;
                for (var _i = 0; _i < _n; _i++) if (!_done[_i] && _dist[_i] < _least) { _least = _dist[_i]; _at = _i; }
                if (_at < 0) break;
                _done[_at] = true;
                for (var _i = 0; _i < _n; _i++)
                {
                    if (_done[_i] || !hops(_all[_at], _all[_i])) continue;
                    var _t = _least + 45 + abs(_all[_i].d - ((_at == 0) ? _d0 : _all[_at].d)) / 3.3 + ((_all[_i].kind == "crack") ? 30 : 0);
                    if (_t < _dist[_i]) { _dist[_i] = _t; _via[_i] = _at; }
                }
            }

            // What for?
            var _sack = array_length(_p.sack), _need = GODS_WIN - array_length(_p.gems), _up = _b.god >= 0 && gods[_b.god].up;
            var _best = undefined, _least = 100000, _to = 0;
            for (var _i = 0; _i < _n; _i++)
            {
                if (_dist[_i] >= 100000) continue;
                var _l = _all[_i], _good = cpu_good(_p, _l);
                if (_l == ledge && _sack > 0 && _dist[_i] * 0.7 - 40 < _least) { _least = _dist[_i] * 0.7 - 40; _best = { kind: "home", on: _l, thing: undefined }; _to = _i; }
                if (_sack < _need) for (var _k = 0; _k < array_length(things); _k++)
                {
                    var _g = things[_k];
                    if (_g.on != _l || _g.pid != _p.pid || !(_g.state == "rest" || (_g.state == "fly" && _g.age > _sk.react)) || (_g.state == "rest" && _g.kind != "gem" && _g.age < _sk.react)) continue;
                    // (Once it blinks he sees that there's not much time.)
                    if (_g.state == "rest" && _g.life - _g.age < GODS_GEM_FADE && _g.life - _g.age < _dist[_i]) continue;
                    if (!_good && _l.life - _l.age < _dist[_i] + 20) continue;
                    var _t = _dist[_i] + ((_g.kind == "gem") ? 0 : 110);
                    if (_t < _least) { _least = _t; _best = { kind: "thing", on: _l, thing: _g }; _to = _i; }
                }
                if (!_good || _l.kind == "crack" || _l == ledge) continue;
                if (_l.d + _l.half - 6 >= cpu_reach(_p))
                {
                    // (Will the gem come by there?)
                    var _gy = cpu_gem_y(_dist[_i] + 40), _t = _dist[_i] + 170 + ((_gy < _l.y && _gy > _l.y - 140) ? 0 : 130) + (_up ? 60 : 0);
                    // (Not to and fro.)
                    if (!is_undefined(_b.goal) && _b.goal.kind == "perch" && _b.goal.on == _l) _t -= 60;
                    if (_t < _least) { _least = _t; _best = { kind: "perch", on: _l, thing: undefined }; _to = _i; }
                }
                var _t = 5000 - _l.d * 4 + _dist[_i];
                if (_t < _least) { _least = _t; _best = { kind: "stay", on: _l, thing: undefined }; _to = _i; }
            }
            if (is_undefined(_best)) _best = { kind: "stay", on: cpu_good(_p, _from) ? _from : ledge, thing: undefined };
            if (is_undefined(_b.goal) || _b.goal.kind != _best.kind || _b.goal.on != _best.on) { _b.still = 0; _b.fail = 0; _b.wait = 0; }
            _b.goal = _best;
            _b.path = [];
            _b.at = 0;
            for (var _i = _to; _i > 0; _i = _via[_i]) array_insert(_b.path, 0, _all[_i]);
        };

        /// Snake _p, on a platform, goes on with its plan. Returns which way it presses: 1 to the column, -1 away from it.
        cpu_go = function(_p, _b, _c)
        {
            var _sk = _b.skill, _on = _p.on, _d = from_side(_p.pid, _p.x), _vd = _p.vx * _p.side;
            _b.aim = undefined;
            if (_b.minding) { var _way = cpu_dodge(_p, _b, _c, _d, _vd); if (!is_undefined(_way)) return _way; }
            // (A platform that shakes or smokes: away, and no time to rest.)
            var _hurry = !cpu_good(_p, _on) || _on.kind == "crack";
            if (_hurry) _b.rest = 0;
            if (--_b.think <= 0 || is_undefined(_b.goal)) { _b.think = _hurry ? 8 : _sk.think + irandom(4); cpu_plan(_p, _b); }
            if (_b.rest > 0) { _b.rest--; return 0; }

            if (_b.at < array_length(_b.path) && _on == _b.path[_b.at]) { _b.at++; _b.still = 0; _b.fail = 0; _b.wait = 0; }
            if (_b.at < array_length(_b.path))
            {
                var _l = _b.path[_b.at], _in = max(0, _on.half - 5);
                if (_l != ledge && (_l.age >= _l.life || (_l.fire > 0 && _l.fire < 60 + GODS_BURN))) { _b.think = min(_b.think, 2); return 0; }
                // From as near to it as he gets; through his platform if it's under it.
                var _from = clamp(_l.d, _on.d - _in, _on.d + _in), _drop = _on != ledge && _l.y > _on.y + 24 && abs(_d - _l.d) < _l.half + 30;
                if (_on == ledge) _from = clamp(_from, 14, GODS_HOME - 4);
                var _off = abs(_from - _d), _there = _off < 6 && abs(_vd) < 1;
                if (_there || _hurry) _b.still++;
                if (_b.run > 0) { _b.run--; return (_from > _on.d) ? -1 : 1; }
                if (((_there || _hurry) && _b.still > (_hurry ? _sk.settle / 2 : _sk.settle)) || ((_sk.settle < 10 || _b.fail > 7) && t mod 2 == 0))
                {
                    var _land = max(0, _l.half - 12), _slip = random_range(-1, 1) * _sk.slip, _to = clamp(_d - _l.d, -_land, _land);
                    _b.top = cpu_top(_p, _l);
                    var _r = cpu_try(_p, _d, _p.y, _vd, 0, _drop ? "drop" : "jump", _l, _to, _b.top, _b.minding);
                    // (If he can't get there from here: with a run-up; or anywhere else that isn't where he is.)
                    if ((_r.on == _l || (_b.fail > 16 && !is_undefined(_r.on) && _r.on != _on && cpu_good(_p, _r.on))) && (!_r.hurt || _b.wait > 120))
                    {
                        _c.jump_pressed = true;
                        _c.jump_held = true;
                        _c.down = _drop;
                        _b.aim = _l;
                        _b.off = _to + _slip;
                        _b.saves = random(1) < _sk.save;
                        _b.still = 0;
                        return cpu_steer(_d, _vd, _l.d + _b.off);
                    }
                    if (_r.hurt) _b.wait++;
                    else if (_there)
                    {
                        _b.fail++;
                        if (_b.fail == 8) _b.run = 12;
                        if (_b.fail > 26) { _l.no_t = t + 200; _b.fail = 0; _b.think = 0; }
                    }
                }
                return cpu_halt(_vd, cpu_steer(_d, _vd, _from));
            }

            // There.
            if (_on != _b.goal.on) { _b.think = min(_b.think, 3); return 0; }
            switch (_b.goal.kind)
            {
                case "home": if (array_length(_p.sack) == 0) { _b.goal = undefined; _b.rest = irandom_range(_sk.rest[0], _sk.rest[1]); return 0; } return cpu_halt(_vd, cpu_steer(_d, _vd, 52));
                case "thing":
                    if (!array_contains(things, _b.goal.thing)) { _b.goal = undefined; _b.think = min(_b.think, 6); return 0; }
                    return cpu_halt(_vd, cpu_steer(_d, _vd, _on.d + _b.goal.thing.off));
                case "perch": return cpu_gem(_p, _b, _c, _d, _vd);
            }
            return cpu_halt(_vd, cpu_steer(_d, _vd, _on.d));
        };

        /// (On the ground he stops by letting go, without looking back.)
        cpu_halt = function(_vd, _dir) { return (_dir * _vd < -0.4) ? 0 : _dir; };

        /// Where on platform _on he waits for the god: near the column.
        cpu_place = function(_p, _on) { return min(_on.d + _on.half - 6, (_p.long_t > 60) ? 430 : 484); };

        /// True if he tries the gem now.
        cpu_wants = function(_p, _b)
        {
            if (turn_t > 0 || _b.yawns || _p.tongue_t > 0 || array_length(_p.sack) + array_length(_p.gems) >= GODS_WIN) return false;
            return (_b.state == "sleep" && _b.state_t > _b.skill.react / 2) || (_b.state == "yawn" && _b.hasty && _b.state_t > 20);
        };

        /// By the column: he waits, and jumps at the right moment.
        cpu_gem = function(_p, _b, _c, _d, _vd)
        {
            var _on = _p.on, _place = cpu_place(_p, _on);
            if (cpu_wants(_p, _b) && _p.tongue_cd < 8 && _d > cpu_reach(_p) - 12 && t mod 2 == 0)
            {
                _b.top = cpu_gem_y(30) - 6;
                var _r = cpu_try(_p, _d, _p.y, _vd, 0, "jump", _on, _place - _on.d, _b.top, _b.minding, true);
                // (If the gem is at his height he needs no jump: see cpu_tongue.)
                if (_r.got > 0 && !is_undefined(_r.on) && !_r.hurt && abs(_p.y + 6 - cpu_gem_y(12)) > 12)
                {
                    _c.jump_pressed = true;
                    _c.jump_held = true;
                    _b.aim = _on;
                    _b.off = _place - _on.d;
                    _b.late = random_range(-1, 1) * _b.skill.off;
                    _b.saves = random(1) < _b.skill.save;
                    return cpu_steer(_d, _vd, _place);
                }
            }
            return cpu_halt(_vd, cpu_steer(_d, _vd, _place));
        };

        /// In the air: to where he wants to land.
        cpu_fall = function(_p, _b)
        {
            var _d = from_side(_p.pid, _p.x), _vd = _p.vx * _p.side;
            if (_b.saves && (is_undefined(_b.aim) || t mod 6 == 0))
            {
                // Will that do? If not, somewhere else, if he sees it in time.
                if (is_undefined(_b.aim) || is_undefined(cpu_try(_p, _d, _p.y, _vd, _p.vy, "air", _b.aim, _b.off, _b.top, false).on))
                {
                    var _best = undefined, _least = 100000;
                    for (var _i = -1; _i < array_length(plats); _i++)
                    {
                        var _l = (_i < 0) ? ledge : plats[_i];
                        if (_i >= 0 && (_l.pid != _p.pid || _l.y < _p.y)) continue;
                        var _far = abs(_l.d - _d);
                        if (_far >= _least || _far > 330) continue;
                        if (!is_undefined(cpu_try(_p, _d, _p.y, _vd, _p.vy, "air", _l, 0, _b.top, false).on)) { _least = _far; _best = _l; }
                    }
                    if (!is_undefined(_best)) { _b.aim = _best; _b.off = 0; }
                }
            }
            if (is_undefined(_b.aim)) return 0;
            return cpu_steer(_d, _vd, cpu_plat_d(_b.aim, 10) + _b.off);
        };

        /// His tongue: at the gem when it will be before him, or for what lies there. _dir: which way he wanted to press; returns which way he does.
        cpu_tongue = function(_p, _b, _c, _dir)
        {
            if (_p.tongue_t > 0 || _p.tongue_cd > 0) return _dir;
            var _d = from_side(_p.pid, _p.x), _vd = _p.vx * _p.side;
            if (cpu_wants(_p, _b) && _d > cpu_reach(_p) - 20 && !_c.jump_pressed)
            {
                // (It's all the way out about 8 steps after he shoots it.)
                var _k = 8 + round(_b.late), _y = _p.y;
                if (!_p.ground) _y += _p.vy * _k + (_p.lift ? SNOW_LIFT : 0.45) * _k * (_k + 1) / 2;
                if (abs(_y + 6 - cpu_gem_y(_k)) < 9 && min(GODS_NEAR, _d + _vd * _k) >= cpu_reach(_p))
                {
                    _c.tongue = true;
                    _b.late = random_range(-1, 1) * _b.skill.off;
                    return 1;
                }
            }
            for (var _i = 0; _i < array_length(things); _i++)
            {
                var _g = things[_i], _far = (_g.x - mouth_x(_p)) * _p.facing;
                if (_g.pid != _p.pid || _g.state != "rest" || _g.age < _b.skill.react || _far < 6 || _far > GODS_TONGUE || abs(_g.y - _p.y - 6 - (_p.ground ? 0 : _p.vy * 5)) > 10) continue;
                _c.tongue = true;
                return (_dir == _p.facing * _p.side) ? _dir : 0;
            }
            return _dir;
        };

        /// A breath of magic on its way to him: he parries it, if he sees it. Returns which way he turns for it (0: none).
        cpu_parry = function(_p, _b)
        {
            if (_p.parry_cd > 0 || _p.safe_t > 0 || (!_p.ground && _p.parry_air)) return 0;
            for (var _i = 0; _i < array_length(magic); _i++)
            {
                var _m = magic[_i];
                if (_m.kind != "breath" || _m.pid != _p.pid) continue;
                // (Each time it comes his way he may see it, or not.)
                if ((_m[$ "cpu_for"] ?? "") != string(_p.pid) + string(_m.back)) { _m.cpu_for = string(_p.pid) + string(_m.back); _m.cpu_sees = random(1) < _b.skill.parry; _m.cpu_late = random_range(-1, 1) * _b.skill.off; }
                if (!_m.cpu_sees) continue;
                var _left = (point_distance(_m.x, _m.y, _p.x, _p.y - 3) - GODS_PARRY_R) / point_distance(0, 0, _m.vx, _m.vy);
                if (_left > PARRY_WIND + 5 + _m.cpu_late || _left < 0) continue;
                _b.dodge_t = 0;
                return (_m.x >= _p.x) ? _p.side : -_p.side;
            }
            return 0;
        };

        /// Something deadly on its way to where he is: out of its way. Returns which way he presses; undefined if there's nothing.
        cpu_dodge = function(_p, _b, _c, _d, _vd)
        {
            var _pid = _p.pid, _on = _p.on;
            if (_b.dodge_t > 0) { _b.dodge_t--; return cpu_steer(_d, _vd, _b.dodge_d); }
            if (_p.fresh_t > 30 || (array_length(magic) == 0 && array_length(vines) == 0) || t mod 3 > 0) return undefined;
            var _when = 0;
            for (var _k = 3; _k < _b.skill.see && _when == 0; _k += 3) if (cpu_foe(_pid, _d + _vd * min(_k, 6), _p.y, _k)) _when = _k;
            if (_when == 0) return undefined;
            // A few steps aside, if that's enough...
            var _in = max(0, _on.half - 4);
            var _way = choose(-1, 1);
            for (var _i = 0; _i < 10; _i++)
            {
                _way = -_way;
                var _to = clamp(_d + _way * (26 + (_i div 2) * 14), (_on == ledge) ? 14 : _on.d - _in, _on.d + _in), _time = abs(_to - _d) / 2.6 + 4, _ok = _time < _when + 6;
                for (var _k = _when; _k < _when + 24 && _ok; _k += 3) if (cpu_foe(_pid, lerp(_d, _to, min(1, _k / _time)), _p.y, _k)) _ok = false;
                if (!_ok) continue;
                _b.dodge_d = _to;
                _b.dodge_t = _when + 8;
                return cpu_steer(_d, _vd, _to);
            }
            // ... or else to another platform.
            for (var _i = -1; _i < array_length(plats); _i++)
            {
                var _l = (_i < 0) ? ledge : plats[_i];
                if (_l == _on || !cpu_good(_p, _l) || !hops(_on, _l)) continue;
                _b.top = cpu_top(_p, _l);
                var _land = max(0, _l.half - 12), _off = clamp(_d - _l.d, -_land, _land), _r = cpu_try(_p, _d, _p.y, _vd, 0, "jump", _l, _off, _b.top, true);
                if (_r.on != _l || _r.hurt) continue;
                _c.jump_pressed = true;
                _c.jump_held = true;
                _b.aim = _l;
                _b.off = _off;
                _b.think = 0;
                return cpu_steer(_d, _vd, _l.d + _off);
            }
            return undefined;
        };
    }
}
