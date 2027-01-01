/// BEST SERVED COLD AGAINST THE COMPUTER: the snowball duel (scr_xmas_snow) with Ari (see scr_xmas_cpu) on the right.
///
/// HissSnowCpu is the ordinary duel. Only player 2's keys come from decide(), which each step looks at the duel as a player would
/// and says what it presses:
///  - a turn: he strolls to another place, rests a bit, and then looks for a throw that works from there (find_throw): how long
///    to hold the ball, and how to turn the aim, so that it gets into the basket where that will be by then; or, now and then, into the other
///    snake's face. Then he throws it, not quite as he meant to (hold_off and aim_off).
///  - his basket: a snowball on its way there he may see, after a moment. Then he works out where he can meet it (find_block), goes
///    there, jumps if he has to, and parries, a bit too early or too late (slip).
/// While he's snow-blind he mostly sees none.

/// How good he is: easy, normal and hard.
function xmas_snow_cpu_skills()
{
    static _all =
    [
        // see: how many of the other snake's snowballs he sees (0 to 1), and react: after how many steps; slip: how many steps
        // his parry is off, at most; rest: steps between two throws (from, to); hold_off, aim_off: how much a throw is off, as a rule: in steps it's
        // held, and in steps the aim is turned (SNOW_AIM each); back: how far from his side of the screen he throws from (from, to); face: how often he throws at the snake instead of the basket.
        { see: 0.2,  react: 36, slip: 12, rest: [180, 310], back: [200, 400], hold_off: 9,   aim_off: 4.5, face: 0.05 },
        { see: 0.45, react: 26, slip: 9,  rest: [120, 220], back: [190, 370], hold_off: 5.8, aim_off: 2.9, face: 0.12 },
        { see: 0.65, react: 20, slip: 7,  rest: [80, 160],  back: [170, 330], hold_off: 3.6, aim_off: 1.8, face: 0.2 },
    ];
    return _all;
}

/// A duel against him. _first: the player's snake; _level: how good he is (1 to 3). The snow_... are HissSnow's own functions.
function HissSnowCpu(_first, _level) : HissSnow(_first) constructor
{
    minds = [];                 // what each snake has in mind, if the computer plays it
    for (var _i = 0; _i < 2; _i++) array_push(minds,
    {
        skill: xmas_snow_cpu_skills()[_level - 1],
        spot: SNOW_W / 2 - snakes[_i].side * 230,       // where he goes for his next throw...
        rest: 50,                                       // ... and steps until it
        hold: 0, turns: 0,                              // the throw he's at: the serve_t at which he lets go; steps left to turn the aim (above 0: flatter)
        ball: undefined, ball_t: 0, sees: false,        // the other snake's snowball, the steps since he knows of it, and if he does anything about it
        block: undefined,                               // how: { x, y (where he meets it), left (steps until then) }
    });
    goal_text = "Ari, Peto's bad eldest cousin, is after your basket. Bury him before he buries you!";

    controls = function(_p) { return (_p.pid == 0) ? read_controls(0, 1) : decide(_p); };
    key_set = function(_p) { return "p1"; };
    label = function(_pid) { return (_pid == 0) ? "YOU" : "CPU"; };
    award = function(_who) { obj_game.xmas.cpu_won[winner]++; };
    tally = function() { return xmas_cpu_score(); };

    // He has words of his own.
    snow_tell = tell;
    tell = function(_p, _text, _col = c_white, _time = 60)
    {
        static _words =
        {
            go: ["PREPARE TO FREEZE!", "LAST ONE IN IS A WORM!", "WATCH AND LEARN!"],
            got: ["TOO EASY!", "HISS HISS HISS!", "IS THAT YOUR BASKET?", "READ IT AND WEEP!"],
            one: ["SAY GOODBYE!", "ONE MORE, LITTLE SNAKE!"],
            block: ["ARI-VEDERCI!", "DENIED!", "NOT TODAY!"],
            face: ["RIGHT IN THE FACE!", "SMILE!"],
            net: ["WHO PUT THAT NET THERE?", "BAH!"],
            close: ["THE RING MOVED!", "GRRR!"],
            far: ["I MEANT TO DO THAT!", "MY HAT SLIPPED!"],
            sees: ["YOU'LL PAY FOR THAT!"],
            lost: ["IMPOSSIBLE!", "I'M TELLING GRANDMA!"],
        };
        if (_p.pid == 1)
        {
            var _key = "";
            switch (_text)
            {
                case "GO!": _key = "go"; break;
                case "GOT IT!": _key = "got"; break;
                case "ONE MORE!": _key = "one"; break;
                case "BLOCKED!": _key = "block"; break;
                case "BULLSEYE!": _key = "face"; break;
                case "IN THE NET!": _key = "net"; break;
                case "SO CLOSE!": _key = "close"; break;
                case "TOO FAR!": _key = "far"; break;
                case "I CAN SEE!": _key = "sees"; break;
                case "UH-OH!": _key = "lost"; break;
            }
            if (_key != "") { var _list = _words[$ _key]; _text = _list[irandom(array_length(_list) - 1)]; _time += 20; }
        }
        snow_tell(_p, _text, _col, _time);
    };

    // ---------- What he presses ----------

    /// The keys snake _p presses in this step.
    static decide = function(_p)
    {
        var _c = { left: false, right: false, down: false, jump_pressed: false, jump_held: false, tongue: false, tongue_held: false, roll_held: false, boost: false, parry: false };
        if (phase != "go" || winner >= 0) return _c;
        var _b = minds[_p.pid];
        watch(_p, _b);
        if (!is_undefined(_b.block))
        {
            // (A throw that is over before that, he still finishes.)
            if (_p.serve_t == 0 || _b.hold - _p.serve_t > _b.block.left - 30) { meet(_p, _b, _c); return _c; }
        }
        if (_p.serve_t > 0) { swing(_p, _b, _c); return _c; }
        if (_p.parry_t > 0) return _c;
        _b.rest--;
        if (walk(_p, _b.spot, _c) || !_p.ground || _p.blind_t > 0 || has_ball(_p.pid) || _b.rest > 0) return _c;
        // (Not each step: it takes a while to work out.)
        if (_b.rest mod 3 != 0 || !find_throw(_p, _b)) return _c;
        _c.tongue = true;
        _c.tongue_held = true;
        return _c;
    };

    /// Snake _p goes to _x. True while it's on its way.
    static walk = function(_p, _x, _c)
    {
        // (It slides on a bit.)
        var _d = _x - _p.x - sign(_p.vx) * sqr(_p.vx) / 0.8;
        if (abs(_d) > 5) { if (_d > 0) _c.right = true; else _c.left = true; }
        return abs(_x - _p.x) > 10 || abs(_p.vx) > 0.5;
    };

    /// About 0, mostly less than _by away from it, and never more than twice that.
    static off = function(_by) { return (random_range(-1, 1) + random_range(-1, 1)) * _by; };

    // ---------- His throws ----------

    /// Works out a throw for snake _p that begins now. False if there is none.
    static find_throw = function(_p, _b)
    {
        var _it = snakes[1 - _p.pid], _sk = _b.skill, _best = -1;
        var _face = random(1) < _sk.face && _it.blind_t == 0 && _it.clear_t == 0 && _it.ground;
        var _was_aim = _p.aim;
        for (var _n = irandom_range(22, 24); _n < SNOW_SCOOP + SNOW_TOSS - 4; _n += 3)
        {
            // (The aim needs its time, too.)
            var _most = _n - SNOW_SCOOP - 5;
            for (var _k = irandom_range(-27, -26); _k <= 27; _k += 2)
            {
                if (abs(_k) > _most) continue;
                var _aim = _was_aim - _k * SNOW_AIM;
                if (_aim < SNOW_AIM_LOW || _aim > SNOW_AIM_HIGH) continue;
                _p.aim = _aim;
                _p.serve_t = _n;
                var _from = ball_at(_p), _v = shot(_p);
                _p.serve_t = 0;
                if (!(_face ? hits(_from, _v, _it) : goes_in(_from, _v, _p, play_t + _n - 2))) continue;
                var _good = random(1);
                if (_good > _best) { _best = _good; _b.hold = _n; _b.turns = _k; }
            }
        }
        _p.aim = _was_aim;
        if (_best < 0) return false;
        _b.hold = clamp(_b.hold + round(off(_sk.hold_off)), SNOW_SCOOP + 4, SNOW_SCOOP + SNOW_TOSS - 2);
        _b.turns += round(off(_sk.aim_off));
        // His next place, and his rest.
        _b.spot = from_side(_p.pid, random_range(_sk.back[0], _sk.back[1]));
        _b.rest = irandom_range(_sk.rest[0], _sk.rest[1]);
        return true;
    };

    /// How high a snowball from _from with the speed _v is after _n steps.
    static height_at = function(_from, _v, _n) { return _from[1] + _v[1] * _n + SNOW_FALL * _n * (_n + 1) / 2; };

    /// True if that snowball gets over the net.
    static clears = function(_from, _v) { return height_at(_from, _v, (SNOW_W / 2 - _from[0]) / _v[0]) < SNOW_NET_TOP - 16; };

    /// True if it gets into the other snake, _it, as it stands now.
    static hits = function(_from, _v, _it) { return clears(_from, _v) && abs(height_at(_from, _v, (_it.x - _from[0]) / _v[0]) - _it.y + 3) < 12; };

    /// True if it gets into the basket behind the other snake, over that one. _at: the play_t just before it starts to fly.
    static goes_in = function(_from, _v, _p, _at)
    {
        var _it = snakes[1 - _p.pid], _m = rigs[1 - _p.pid];
        if (!clears(_from, _v)) return false;
        if (height_at(_from, _v, (_it.x - _from[0]) / _v[0]) > _it.y - 50) return false;
        // Where it is at the basket's x; then how far past the ring's middle, along the ring (see meets).
        var _n = (_m.x - _from[0]) / _v[0], _miss = height_at(_from, _v, _n) - basket_y(_at + _n);
        var _l = looks(_m), _vy = _v[1] + SNOW_FALL * _n, _in = -(_v[0] * _l[0] + _vy * _l[1]);
        return _in > 0.35 * point_distance(0, 0, _v[0], _vy) && abs(_miss * _v[0] / _in) < SNOW_RING * 0.5;
    };

    /// He holds the ball up, turns the aim, and lets go.
    static swing = function(_p, _b, _c)
    {
        _c.tongue_held = _p.serve_t < _b.hold - 1;
        if (_p.serve_t <= SNOW_SCOOP + 2 || _b.turns == 0) return;
        // (To the net is flatter.)
        if ((_b.turns > 0) == (_p.side > 0)) _c.right = true; else _c.left = true;
        _b.turns -= sign(_b.turns);
    };

    // ---------- His basket ----------

    /// Snake _p keeps an eye on the other one's snowball.
    static watch = function(_p, _b)
    {
        var _ball = undefined;
        for (var _i = 0; _i < array_length(balls); _i++) if (balls[_i].pid != _p.pid && balls[_i].served) _ball = balls[_i];
        if (is_undefined(_ball)) { _b.ball = undefined; _b.block = undefined; return; }
        if (_b.ball != _ball)
        {
            _b.ball = _ball;
            _b.ball_t = 0;
            _b.block = undefined;
            _b.sees = random(1) < _b.skill.see * ((_p.blind_t > SNOW_SLIDE) ? 0.3 : 1);
        }
        _b.ball_t++;
        if (!is_undefined(_b.block)) _b.block.left--;
        else if (_b.sees && _b.ball_t == _b.skill.react) _b.block = find_block(_p, _b, _ball);
    };

    /// How many steps a jump takes to get _high.
    static jump_time = function(_high)
    {
        var _up = 0, _v = 11.4, _n = 0;
        while (_up < _high && _v > 0) { _v -= SNOW_LIFT; _up += _v; _n++; }
        return _n;
    };

    /// Where and when snake _p can meet snowball _ball: { x, y, left }; undefined if it needn't, or can't.
    static find_block = function(_p, _b, _ball)
    {
        var _m = rigs[_p.pid], _l = looks(_m), _mid = SNOW_W / 2, _by = -_p.side;
        var _x = _ball.x, _y = _ball.y, _vy = _ball.vy, _way = [], _comes = false, _stand = SNOW_FLOOR - 15;
        for (var _n = 1; _n < 220; _n++)
        {
            var _ox = _x, _oy = _y;
            _vy += SNOW_FALL;
            _x += _ball.vx;
            _y += _vy;
            if ((_ox - _mid) * _by < 0 && (_x - _mid) * _by >= 0 && _y > SNOW_NET_TOP - 4) return undefined;
            if (_y > SNOW_FLOOR - 6) break;
            array_push(_way, [_x, _y]);
            // (It comes at him: he only holds his shield up.)
            if (_p.ground && point_distance(_x, _y, _p.x, _p.y - 3) < 30) return { x: _p.x, y: _p.y, left: _n + round(off(_b.skill.slip / 2)) };
            var _y1 = basket_y(_ball.at + _n - 1), _y2 = basket_y(_ball.at + _n);
            var _s1 = (_ox - _m.x) * _l[0] + (_oy - _y1) * _l[1], _s2 = (_x - _m.x) * _l[0] + (_y - _y2) * _l[1];
            if (_s1 <= 0 || _s2 > 0) continue;
            var _q = _s1 / (_s1 - _s2);
            _comes = point_distance(lerp(_ox, _x, _q), lerp(_oy, _y, _q), _m.x, lerp(_y1, _y2, _q)) <= SNOW_RING + SNOW_RIM;
            break;
        }
        if (!_comes) return undefined;
        // The place where he has the most time to spare.
        var _best = undefined, _most = 0, _x1 = min(from_side(_p.pid, SNOW_BACK), _mid - _p.side * SNOW_FRONT), _x2 = max(from_side(_p.pid, SNOW_BACK), _mid - _p.side * SNOW_FRONT);
        for (var _n = 0; _n < array_length(_way); _n++)
        {
            var _w = _way[_n], _to = clamp(_w[0], _x1, _x2), _high = max(0, _stand - _w[1]);
            if (abs(_to - _w[0]) > 24 || _high > 236) continue;
            var _spare = _n + 1 - abs(_to - _p.x) / 3.3 - 8 - jump_time(_high) - PARRY_WIND - 6;
            if (_spare > _most) { _most = _spare; _best = { x: _to, y: _stand + 3 - _high, left: _n + 1 }; }
        }
        if (!is_undefined(_best)) _best.left += round(off(_b.skill.slip / 2));
        return _best;
    };

    /// Snake _p goes to meet the snowball, and parries it.
    static meet = function(_p, _b, _c)
    {
        var _w = _b.block, _high = SNOW_FLOOR - 12 - _w.y, _early = PARRY_WIND + 6;
        if (_w.left < -PARRY_TIME) { _b.block = undefined; return; }
        walk(_p, _w.x, _c);
        if (_high > 24)
        {
            if (_p.ground && _p.parry_t == 0 && _w.left > 0 && _w.left <= jump_time(_high) + _early) { _c.jump_pressed = true; _c.jump_held = true; }
            else if (!_p.ground) _c.jump_held = _p.y > _w.y;
        }
        if (_w.left <= _early && _w.left > 0 && _p.parry_t == 0) _c.parry = true;
    };
}
