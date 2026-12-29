/// BEST SERVED COLD, HOW TO PLAY: the pages before the snowball duel (see scr_xmas_howto). The duel in their window is
/// the real one (HissSnow), only its two snakes are played by the scripts below, so it always shows the rules, speeds
/// and sizes as they are in scr_xmas_snow. The snake of the player at this PC is the one that shows how it's done.

/// The pages. _first: player 1's snake; _me: the player whose side is shown (online: this PC's).
function xmas_snow_howto(_first, _me)
{
    static _pages =
    [
        {
            title: "THE GOAL",
            text: ["Throw snowballs over the net, into the basket BEHIND your rival.",
                   "The first to fill it with " + string(SNOW_FILL) + " snowballs buries the other one in snow, and wins!"],
            keys: [{ acts: ["tongue"], label: ["THROW A", "SNOWBALL"] }],
        },
        {
            title: "THROW A SNOWBALL",
            text: ["On the ground, HOLD the key: up goes the ball. LET GO: your tail hits it.",
                   "The longer you hold, the harder the hit. The dots show where it would fly."],
            keys: [{ acts: ["tongue"], label: ["HOLD, THEN", "LET GO"] }, { acts: ["left", "right"], label: ["AIM, WHILE", "YOU HOLD"] }],
        },
        {
            title: "GUARD YOUR BASKET",
            text: ["Hold jump longer to get higher. Jump in the way of your rival's snowball,",
                   "and press parry just before it reaches you: your tail breaks it."],
            keys: [{ acts: ["left", "right"], label: ["RUN"] }, { acts: ["jump"], label: ["JUMP", "HOLD: HIGHER"] }, { acts: ["parry"], label: ["PARRY"] }],
        },
        {
            title: "DON'T GET SNOW-BLIND",
            text: ["A snowball in your face: snow covers your side for " + string(SNOW_BLIND div 60) + " seconds, and you can't throw.",
                   "Each further hit adds a second. You can still run, jump and parry."],
            keys: [{ acts: ["tongue"], label: ["DOESN'T WORK", "WHILE BLIND"] }, { acts: ["jump"], label: ["JUMP"] }, { acts: ["parry"], label: ["PARRY"] }],
        },
    ];
    return new HissHowTo("BEST SERVED COLD", _pages, method({ first: _first, me: _me }, function(_page) { return new HissSnowDemo(first, me, _page); }));
}

/// The duel in the window of page _page.
function HissSnowDemo(_first, _me, _page) : HissSnow(_first) constructor
{
    page = _page;
    teacher = _me;              // the snake that shows it; the other one is its rival
    clock = 0;                  // steps since it began
    done = false;
    quiet = false;
    hint = "";
    vain = "";
    text_size = 1.5;            // (the window is small)
    lit = { left: 0, right: 0, jump: 0, tongue: 0, parry: 0 };
    blocked = 0;                // steps since the teacher parried a ball (0: not yet)
    phase = "go";
    t = 1;
    for (var _i = 0; _i < 2; _i++)
    {
        snakes[_i].thrown = -1;         // the step from which its last snowball was to be served
        snakes[_i].blinks = 0;          // steps it has been blind
    }
    // How high the baskets are at the start: so that the serves below come at a good moment.
    play_t = [340, 290, 330, 0][_page];
    if (_page == 0)
    {
        // Nearly full already.
        var _m = rigs[1 - teacher];
        _m.n = SNOW_FILL - 2;
        _m.tilt = lerp(SNOW_TILT, 90, _m.n / SNOW_FILL);
    }

    label = function(_pid) { return (_pid == teacher) ? "YOU" : "RIVAL"; };
    sound = function(_name) { if (!quiet) obj_game.play_sfx(obj_game.sfx[$ _name]); };
    chime = function(_name) { if (!quiet) xmas_sfx(_name); };
    award = function(_who) {};

    controls = function(_p)
    {
        var _c = { left: false, right: false, down: false, jump_pressed: false, jump_held: false, tongue: false, tongue_held: false, roll_held: false, boost: false, parry: false };
        if (winner >= 0) return _c;
        if (_p.pid == teacher) teach(_p, _c); else rival(_p, _c);
        if (_p.pid != teacher) return _c;
        if (_c.left) lit.left = 3;
        if (_c.right) lit.right = 3;
        if (_c.jump_held) lit.jump = 3;
        if (_c.tongue_held) lit.tongue = 3;
        if (_c.parry) lit.parry = 16;
        return _c;
    };

    snow_step = step;
    step = function()
    {
        clock++;
        var _names = ["left", "right", "jump", "tongue", "parry"];
        for (var _i = 0; _i < 5; _i++) if (lit[$ _names[_i]] > 0) lit[$ _names[_i]]--;
        snow_step();
        if (blocked > 0) blocked++;
        vain = (page == 3 && snakes[teacher].blind_t > 0) ? "tongue" : "";
        if (winner >= 0) hint = "YOU WIN!";
        // (Long before the end of a real duel. The last number is only in case something didn't happen.)
        if (drop_t > 150 || blocked > 80 || (page == 1 && clock > 430) || clock > 900) done = true;
    };

    snow_block = block;
    block = function(_p, _b) { snow_block(_p, _b); if (_p.pid == teacher) blocked = 1; };

    /// Fills the window.
    static draw_demo = function()
    {
        var _m = matrix_get(matrix_world), _s = HOWTO_W / 640;
        matrix_set(matrix_world, matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, _s, _s, 1), _m));
        draw_world();
        matrix_set(matrix_world, _m);
    };

    // ---------- What the two do ----------

    /// The snake that shows how it's done: what it presses now goes in _c.
    static teach = function(_p, _c)
    {
        var _k = clock;
        switch (page)
        {
            case 0:
                throws(_p, _c, 30, "basket");
                throws(_p, _c, 150, "basket");
                hint = "INTO THE BASKET!";
                if (rigs[1 - teacher].n == SNOW_FILL - 1) hint = "ONE MORE...";
                break;

            case 1:
                // First it lets go too soon; then it takes its time, and turns the aim back and forth.
                throws(_p, _c, 40, 15);
                throws(_p, _c, 190, "basket");
                if (_p.thrown < 0) hint = "";
                else if (_p.thrown < 190) hint = (_c.tongue_held || _p.serve_t > 0) ? "HOLD..." : "TOO SOON: TOO WEAK!";
                else if (_c.tongue || _p.serve_t > 0)
                {
                    var _s = _p.serve_t;
                    if ((_s > 12 && _s <= 18) || (_s > 30 && _s <= 36)) press(_p, _c, -1);
                    else if (_s > 18 && _s <= 30) press(_p, _c, 1);
                    hint = "HOLD... AND AIM...";
                }
                else hint = "LET GO!";
                break;

            case 2:
                hint = "RUN";
                if (_k > 20 && _k <= 50) press(_p, _c, 1);
                if (_k > 60 && _k <= 105) press(_p, _c, -1);
                if (_k > 120)
                {
                    hint = "TAP: A HOP";
                    _c.jump_pressed = _k == 130;
                    _c.jump_held = _k >= 130 && _k < 134;
                }
                if (_k > 170)
                {
                    hint = "HOLD: A HIGH JUMP";
                    _c.jump_pressed = _k == 180;
                    _c.jump_held = _k >= 180 && _k < 224;
                }
                if (_k > 262)
                {
                    hint = (blocked > 0) ? "BLOCKED!" : "JUMP IN ITS WAY, AND PARRY!";
                    if (abs(_p.x - from_side(_p.pid, 150)) > 4 && _p.ground) press(_p, _c, (_p.x - from_side(_p.pid, 150)) * _p.side < 0 ? 1 : -1);
                    guard(_p, _c);
                }
                break;

            case 3:
                if (_p.blinks == 0) hint = "WATCH OUT!";
                if (_p.blind_t == 0) break;
                _p.blinks++;
                hint = "NOW YOU CAN'T THROW!";
                if (_p.note == "+1 SECOND!") hint = "HIT AGAIN!";
                if (snakes[1 - teacher].thrown == 330) hint = "BUT YOU CAN STILL PARRY!";
                // (In vain.)
                if (_p.blinks > 40 && _p.blinks < 130 && _p.blinks mod 30 < 12) { _c.tongue_held = true; _c.tongue = _p.blinks mod 30 == 0; }
                if (snakes[1 - teacher].thrown == 330) guard(_p, _c);
                break;
        }
    };

    /// The other one.
    static rival = function(_p, _c)
    {
        if (page == 2) throws(_p, _c, 285, "basket");
        if (page == 3)
        {
            throws(_p, _c, 20, "snake");
            throws(_p, _c, 170, "snake");
            throws(_p, _c, 330, "snake");
        }
    };

    /// Snake _p presses the key towards the net (_way 1) or away from it (-1).
    static press = function(_p, _c, _way) { if (_way * _p.side > 0) _c.right = true; else _c.left = true; };

    /// Snake _p serves a snowball, at step _from or as soon after it as it can. _goal: it hits it when that gets it into
    /// the "basket" or at the other "snake"; or a number: so many steps after it began.
    static throws = function(_p, _c, _from, _goal)
    {
        if (clock < _from) return;
        if (_p.serve_t == 0)
        {
            if (_from <= _p.thrown || has_ball(_p.pid) || !_p.ground) return;
            _p.thrown = _from;
            _c.tongue = true;
            _c.tongue_held = true;
            return;
        }
        if (_p.thrown != _from) return;
        var _now = is_real(_goal) ? _p.serve_t >= _goal : (_p.serve_t > 14 && would_get(_p, _goal));
        _c.tongue_held = !_now && _p.serve_t < SNOW_SCOOP + SNOW_TOSS - 3;
    };

    /// True if snake _p's ball, hit in this step, would get into the "basket" or to the other "snake". (As in meets.)
    static would_get = function(_p, _goal)
    {
        // (serve goes one step on before it hits.)
        _p.serve_t++;
        var _b = ball_at(_p), _v = shot(_p);
        _p.serve_t--;
        var _to = snakes[1 - _p.pid], _m = rigs[1 - _p.pid], _n = looks(_m), _mid = SNOW_W / 2;
        var _x = _b[0], _y = _b[1], _vx = _v[0], _vy = _v[1];
        for (var _i = 0; _i < 240; _i++)
        {
            var _ox = _x, _oy = _y, _y1 = basket_y(play_t + _i - 1), _y2 = basket_y(play_t + _i);
            _vy += SNOW_FALL;
            _x += _vx;
            _y += _vy;
            if ((_ox - _mid) * _p.side < 0 && (_x - _mid) * _p.side >= 0 && _y > SNOW_NET_TOP - 12) return false;
            if (point_distance(_x, _y, _to.x, _to.y - 3) < ((_goal == "snake") ? 14 : 40)) return _goal == "snake";
            var _s1 = (_ox - _m.x) * _n[0] + (_oy - _y1) * _n[1], _s2 = (_x - _m.x) * _n[0] + (_y - _y2) * _n[1];
            if (_goal == "basket" && _s1 > 0 && _s2 <= 0)
            {
                var _q = _s1 / (_s1 - _s2);
                if (point_distance(lerp(_ox, _x, _q), lerp(_oy, _y, _q), _m.x, lerp(_y1, _y2, _q)) < SNOW_RING * 0.6) return true;
            }
            if (_y > SNOW_FLOOR - 6) return false;
        }
        return false;
    };

    /// Snake _p gets in the way of the other one's snowball, and parries it.
    static guard = function(_p, _c)
    {
        var _b = undefined;
        for (var _i = 0; _i < array_length(balls); _i++) if (balls[_i].pid != _p.pid && balls[_i].served) _b = balls[_i];
        if (is_undefined(_b)) return;
        // In how many steps it's here, and how high then.
        var _x = _b.x, _y = _b.y, _vy = _b.vy, _n = 0;
        while (abs(_x - _p.x) > 26 && _n < 200) { _vy += SNOW_FALL; _x += _b.vx; _y += _vy; _n++; }
        _y = min(_y, SNOW_FLOOR - 12);
        // ... and how long a jump that high takes.
        var _up = 0, _v = 11.4, _j = 0;
        while (_up < SNOW_FLOOR - 12 - _y && _v > 0) { _v -= SNOW_LIFT; _up += _v; _j++; }
        var _early = PARRY_WIND + 6;
        if (_p.ground && _up > 20 && _n <= _j + _early) { _c.jump_pressed = _p.vy == 0; _c.jump_held = true; }
        else if (!_p.ground) _c.jump_held = _p.y > _y;
        if (_n <= _early && _p.parry_t == 0 && _p.parry_cd == 0) _c.parry = true;
    };
}
