/// BEST SERVED COLD, HOW TO PLAY: the pages before the snowball duel (see scr_xmas_howto), for somebody who has never
/// played such a game. The duel in their window is the real one (HissSnow), only its two snakes are played by the
/// scripts below, so it always shows the rules, speeds and sizes as they are in scr_xmas_snow. The snake of the
/// player at this PC is the one that shows how it's done.

/// The pages' places in the list below.
enum SNOWTO { GOAL, POWER, AIM, SHIELD, BLIND }

/// The pages. _first: player 1's snake; _me: the player whose side is shown (online: this PC's).
function xmas_snow_howto(_first, _me)
{
    static _throw = { acts: ["tongue"], label: ["HOLD, THEN", "LET GO: THROW"] };
    static _aim = { acts: ["left", "right"], each: ["HIGHER", "LOWER"], label: ["WHILE YOU HOLD", "THE THROW KEY"] };
    static _run = { acts: ["left", "right"], label: ["RUN"] };
    static _jump = { acts: ["jump"], label: ["JUMP", "HOLD: HIGHER"] };
    static _shield = { acts: ["parry"], label: ["SHIELD"] };
    static _secs = string(SNOW_BLIND div 60);
    static _pages =
    [
        {
            title: "THE GOAL",
            text: ["Throw snowballs into the basket BEHIND your rival, and guard the one behind you.",
                   "Snowball number " + string(SNOW_FILL) + " brings all the snow down on your rival, and you win!"],
            keys: [_throw],
        },
        {
            title: "HOLD FOR POWER",
            text: ["The longer you HOLD the key, the harder and farther the snowball flies.",
                   "The bar under your snake shows the power. The basket is far: it takes a lot!"],
            keys: [{ acts: ["tongue"], label: ["HOLD LONGER:", "MORE POWER"] }],
        },
        {
            title: "HOW TO AIM",
            text: ["Keep holding the throw key, and press left or right to turn the aim.",
                   "Towards the net is lower, away from it is higher. The dots show the way it will fly."],
            keys: [_throw, _aim],
        },
        {
            title: "YOUR SHIELD",
            text: ["Press the shield key just before a snowball hits you, and it breaks on your tail.",
                   "Is it flying to your basket? Jump in its way, and shield! It lasts only a moment."],
            keys: [_shield, _jump, _run],
        },
        {
            title: "SNOW-BLIND!",
            text: ["Hit without a shield? Snow covers your side for " + _secs + " seconds, and you can't throw.",
                   "Each further hit adds a second. But you can still jump and shield your basket!"],
            keys: [{ acts: ["tongue"], label: ["THROW: NOT", "WHILE BLIND"] }, { acts: ["jump"], label: ["JUMP"] }, _shield],
        },
    ];
    return new HissHowTo("BEST SERVED COLD", _pages, method({ first: _first, me: _me }, function(_page) { return new HissSnowDemo(first, me, _page); }));
}

/// The duel in the window of page _page (a SNOWTO).
function HissSnowDemo(_first, _me, _page) : HissSnow(_first) constructor
{
    page = _page;
    teacher = _me;              // the snake that shows it; the other one is its rival
    mirrored = true;            // the two stand face to face
    clock = 0;                  // steps since it began
    ticks = 0;                  // ... counting those left out in slow motion
    rest_t = 0;                 // steps since everything was shown
    done = false;
    quiet = false;
    hint = "";
    vain = "";
    text_size = 1.5;            // (the window is small)
    dots = 66;                  // (all the way to the basket)
    lit = { left: 0, right: 0, jump: 0, tongue: 0, parry: 0 };
    blocks = 0;                 // snowballs the teacher's shield broke
    hard = 0;                   // how hard its last hit was, for the big bar
    phase = "go";
    t = 1;
    for (var _i = 0; _i < 2; _i++)
    {
        snakes[_i].turn = 0;            // how many of its throws it has begun
        snakes[_i].idle = 0;            // steps since the last one was over
        snakes[_i].hit_at = 0;          // the serve_t at which it hits this one
        snakes[_i].blinks = 0;          // steps it has been blind
    }
    // The rival has nothing to do there, and stands at the net, out of the way.
    if (_page == SNOWTO.POWER || _page == SNOWTO.AIM) place(snakes[1 - teacher], 410);
    // As near to its basket as it gets.
    if (_page == SNOWTO.BLIND) place(snakes[teacher], SNOW_BACK);
    if (_page == SNOWTO.GOAL)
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
        // (In slow motion every other step is left out.)
        ticks++;
        if (is_slow() && ticks mod 2 == 0) return;
        clock++;
        var _names = ["left", "right", "jump", "tongue", "parry"];
        for (var _i = 0; _i < 5; _i++) if (lit[$ _names[_i]] > 0) lit[$ _names[_i]]--;
        snow_step();
        var _p = snakes[teacher];
        if (_p.serve_t > 0) hard = strength(_p);
        vain = (_p.blind_t > 0) ? "tongue" : "";
        if (winner >= 0) hint = "YOU WIN!";
        rest_t = (winner < 0 && shown()) ? rest_t + 1 : 0;
        // (The last number is only in case something didn't happen.)
        if (drop_t > 150 || rest_t > 70 || clock > 1500) done = true;
    };

    snow_block = block;
    block = function(_p, _b) { snow_block(_p, _b); if (_p.pid == teacher) blocks++; };

    // (While the snake defends its basket, blind, its shadow can be seen through the snow: in the duel it can't.)
    snow_cover = draw_cover;
    draw_cover = function(_p)
    {
        snow_cover(_p);
        if (_p.pid != teacher || snakes[1 - teacher].turn < 3) return;
        draw_shadow(_p);
    };

    static place = function(_p, _far)
    {
        _p.x = from_side(_p.pid, _far);
        for (var _k = 0; _k < array_length(_p.segs); _k++) _p.segs[_k] = [_p.x - _p.side * (_k + 1) * 11, _p.y + 4];
    };

    /// True while the teacher holds the ball up, where that's the lesson, or while a snowball comes that it will shield.
    static is_slow = function()
    {
        var _p = snakes[teacher];
        if (page == SNOWTO.POWER || page == SNOWTO.AIM) return _p.serve_t > 0;
        if (page != SNOWTO.SHIELD && (page != SNOWTO.BLIND || snakes[1 - teacher].turn < 3)) return false;
        for (var _i = 0; _i < array_length(balls); _i++)
        {
            var _b = balls[_i];
            if (_b.pid != teacher && _b.served && abs(_b.x - _p.x) < 210) return true;
        }
        return false;
    };

    /// True once all that belongs to the page has been seen.
    static shown = function()
    {
        var _p = snakes[teacher], _it = snakes[1 - teacher];
        switch (page)
        {
            case SNOWTO.GOAL: return false;     // (it ends with the win)
            case SNOWTO.SHIELD: return _it.turn == 2 && _it.idle > 0;
            case SNOWTO.BLIND: return _p.blinks > 0 && _p.blind_t == 0;
        }
        return _p.turn == array_length(throws_of(teacher)) && _p.idle > 0;
    };

    // ---------- Drawing ----------

    /// Fills the window.
    static draw_demo = function()
    {
        var _m = matrix_get(matrix_world), _s = HOWTO_W / 640;
        matrix_set(matrix_world, matrix_multiply(matrix_build(0, 0, 0, 0, 0, 0, _s, _s, 1), _m));
        draw_world();
        matrix_set(matrix_world, _m);
        if (winner >= 0) return;
        if (page == SNOWTO.GOAL) draw_mark(rigs[1 - teacher], "FILL IT!", make_colour_rgb(160, 255, 140));
        if (page == SNOWTO.GOAL || (page == SNOWTO.SHIELD && blocks > 0) || (page == SNOWTO.BLIND && snakes[1 - teacher].turn == 3)) draw_mark(rigs[teacher], "GUARD IT!", make_colour_rgb(255, 150, 130), page != SNOWTO.GOAL);
        if (page == SNOWTO.POWER || page == SNOWTO.AIM) draw_power();
        if (is_slow()) hud_text(HOWTO_W / 2, HOWTO_H - 15, "SLOW MOTION", 0.28, fa_center, make_colour_rgb(190, 210, 255));
    };

    /// The shadow of snake _p, and those of the snowballs, on the snow that covers them, and only there.
    static draw_shadow = function(_p)
    {
        // How much of it can be seen goes in the picture's alpha: nothing, but some where the snow is.
        gpu_set_colorwriteenable(false, false, false, true);
        gpu_set_blendenable(false);
        draw_set_alpha(0);
        draw_rectangle(-8, -8, SNOW_W + 8, SNOW_H + 8, false);
        draw_set_alpha(1);
        gpu_set_blendenable(true);
        snow_cover(_p);
        // All in one colour, without its edges' half-clear dots.
        gpu_set_colorwriteenable(true, true, true, false);
        gpu_set_blendmode_ext(bm_dest_alpha, bm_inv_dest_alpha);
        gpu_set_alphatestenable(true);
        gpu_set_alphatestref(100);
        gpu_set_fog(true, make_colour_rgb(150, 172, 214), 0, 0);
        draw_snake(_p);
        for (var _i = 0; _i < array_length(balls); _i++) draw_ball(balls[_i]);
        gpu_set_fog(false, c_white, 0, 0);
        gpu_set_alphatestenable(false);
        gpu_set_blendmode(bm_normal);
        gpu_set_colorwriteenable(false, false, false, true);
        gpu_set_blendenable(false);
        draw_rectangle(-8, -8, SNOW_W + 8, SNOW_H + 8, false);
        gpu_set_blendenable(true);
        gpu_set_colorwriteenable(true, true, true, true);
    };

    /// An arrow at basket _m, with a word: over it, or _under it, where the snake doesn't jump in front of it.
    static draw_mark = function(_m, _text, _col, _under = false)
    {
        var _s = HOWTO_W / SNOW_W, _x = _m.x * _s, _y = _m.y * _s - 17 + sin(clock * 0.15) * 2;
        if (_under)
        {
            _y += 41;
            draw_set_colour(make_colour_rgb(20, 16, 40));
            draw_triangle(_x - 9, _y, _x + 9, _y, _x, _y - 13, false);
            draw_set_colour(_col);
            draw_triangle(_x - 6, _y - 2, _x + 6, _y - 2, _x, _y - 10, false);
            draw_set_colour(c_white);
            hud_text(clamp(_x, 48, HOWTO_W - 48), _y, _text, 0.36, fa_center, _col);
            return;
        }
        draw_set_colour(make_colour_rgb(20, 16, 40));
        draw_triangle(_x - 9, _y - 11, _x + 9, _y - 11, _x, _y + 2, false);
        draw_set_colour(_col);
        draw_triangle(_x - 6, _y - 9, _x + 6, _y - 9, _x, _y - 1, false);
        draw_set_colour(c_white);
        hud_text(clamp(_x, 48, HOWTO_W - 48), _y - 25, _text, 0.36, fa_center, _col);
        if (_m.pid != teacher) hud_text(clamp(_x, 48, HOWTO_W - 48), _m.y * _s + 20, string(_m.n) + " OF " + string(SNOW_FILL), 0.36, fa_center, c_white);
    };

    /// The bar under the snake once more, big.
    static draw_power = function()
    {
        var _x = HOWTO_W / 2 - 60, _y = 34;
        draw_set_colour(make_colour_rgb(20, 16, 40));
        draw_roundrect_ext(_x - 3, _y - 3, _x + 123, _y + 13, 6, 6, false);
        if (hard > 0) draw_rectangle_colour(_x, _y, _x + 120 * hard, _y + 10, make_colour_rgb(255, 230, 90), merge_colour(make_colour_rgb(255, 230, 90), make_colour_rgb(255, 60, 50), hard), merge_colour(make_colour_rgb(255, 230, 90), make_colour_rgb(255, 60, 50), hard), make_colour_rgb(255, 230, 90), false);
        draw_set_colour(c_white);
        draw_roundrect_ext(_x - 3, _y - 3, _x + 123, _y + 13, 6, 6, true);
        hud_text(HOWTO_W / 2, _y - 1, "POWER", 0.3, fa_center);
    };

    // ---------- What the two do ----------

    /// The throws of player _pid's snake on this page, one after another. wait: steps after the last one was over.
    /// goal: what it should get into, the "basket" or the other "snake" (it waits for a moment when that works), or
    /// how long the key is held, in steps. aim: in degrees. up: the hint while the key is held; off: the one after.
    static throws_of = function(_pid)
    {
        static _mine = [
            [{ wait: 50, goal: "basket", aim: 50, up: "INTO THE BASKET!", off: "INTO THE BASKET!" }, { wait: 30, goal: "basket", aim: 50, up: "ONE MORE...", off: "ONE MORE..." }],
            [{ wait: 30, goal: 15, aim: 50, up: "HOLD SHORT...", off: "WEAK!" }, { wait: 20, goal: 27, aim: 50, up: "HOLD LONGER...", off: "STRONGER!" }, { wait: 20, goal: "basket", aim: 50, up: "HOLD LONG...", off: "STRONG!" }],
            [{ wait: 30, goal: 52, aim: 28, up: "TOWARDS THE NET: LOWER", off: "TOO LOW!" }, { wait: 20, goal: 52, aim: 75, up: "AWAY FROM THE NET: HIGHER", off: "TOO HIGH!" }, { wait: 20, goal: "basket", aim: 50, up: "IN BETWEEN...", off: "JUST RIGHT!" }],
            [],
            [],
        ];
        static _its = [
            [],
            [],
            [],
            [{ wait: 40, goal: "snake", aim: 50 }, { wait: 90, goal: "basket", aim: 50 }],
            [{ wait: 40, goal: "snake", aim: 50 }, { wait: 50, goal: "snake", aim: 50 }, { wait: 24, goal: "basket", aim: 50 }],
        ];
        return (_pid == teacher) ? _mine[page] : _its[page];
    };

    /// The snake that shows how it's done: what it presses now goes in _c.
    static teach = function(_p, _c)
    {
        var _it = snakes[1 - teacher];
        switch (page)
        {
            case SNOWTO.SHIELD:
                if (_it.turn < 2 && blocks == 0) hint = has_ball(_it.pid) ? "WAIT FOR IT... SHIELD!" : ((_it.serve_t > 0) ? "IT'S AIMING AT YOU!" : "");
                else if (blocks > 1) hint = "SAVED!";
                else if (_it.turn == 2) hint = "TO YOUR BASKET: JUMP... AND SHIELD!";
                else hint = (_p.note_t > 0) ? "NO SNOW ON YOU!" : "NOW GUARD YOUR BASKET";
                // (To the basket once the first one is over.)
                if (blocks > 0 && _p.note_t == 0 || _it.turn == 2) stand(_p, _c, SNOW_BACK);
                guard(_p, _c, _it.turn < 2);
                return;

            case SNOWTO.BLIND:
                if (_p.blind_t == 0) { hint = (_p.blinks == 0) ? "WATCH OUT!" : "NOW YOU CAN THROW AGAIN!"; return; }
                _p.blinks++;
                hint = "NOW YOU CAN'T THROW!";
                if (_p.note == "+1 SECOND!") hint = "HIT AGAIN: ONE MORE SECOND!";
                if (_it.turn == 3) hint = (blocks > 0) ? "BLOCKED! YOUR SHIELD STILL WORKS!" : "BUT YOU CAN STILL JUMP AND SHIELD!";
                // (In vain.)
                if (_p.blinks > 40 && _p.blinks < 130 && _p.blinks mod 30 < 12) { _c.tongue_held = true; _c.tongue = _p.blinks mod 30 == 0; }
                if (_it.turn == 3) guard(_p, _c);
                return;
        }
        throws(_p, _c);
    };

    /// The other one.
    static rival = function(_p, _c) { throws(_p, _c); };

    /// Snake _p presses the key towards the net (_way 1) or away from it (-1).
    static press = function(_p, _c, _way) { if (_way * _p.side > 0) _c.right = true; else _c.left = true; };

    /// Snake _p goes to _far from its side of the screen.
    static stand = function(_p, _c, _far)
    {
        var _d = (from_side(_p.pid, _far) - _p.x) * _p.side;
        if (abs(_d) > 6 && _p.ground) press(_p, _c, sign(_d));
    };

    /// Snake _p does its throws (see throws_of).
    static throws = function(_p, _c)
    {
        var _list = throws_of(_p.pid), _show = _p.pid == teacher;
        if (_p.serve_t == 0)
        {
            _p.idle = has_ball(_p.pid) ? 0 : _p.idle + 1;
            if (_p.turn >= array_length(_list) || !_p.ground || _p.blind_t > 0 || _p.parry_t > 0) return;
            var _o = _list[_p.turn], _late = _p.idle - _o.wait;
            if (_late < 0) return;
            if (is_real(_o.goal)) _p.hit_at = _o.goal;
            else
            {
                // (Not each step: it takes a while to work out. In the end it just throws.)
                if (_late mod 4 != 0) return;
                _p.hit_at = when(_p, _o.goal, _o.aim);
                if (_p.hit_at == 0) { if (_late < 400) return; _p.hit_at = 44; }
            }
            _p.turn++;
            _p.idle = 0;
            _c.tongue = true;
            _c.tongue_held = true;
            if (_show) hint = _o.up;
            return;
        }
        var _o = _list[_p.turn - 1];
        // (Everything turns in this step first, then it hits.)
        _c.tongue_held = _p.serve_t < _p.hit_at - 1;
        if (_p.serve_t > SNOW_SCOOP + 2 && abs(_o.aim - _p.aim) > SNOW_AIM * 0.6) press(_p, _c, (_o.aim < _p.aim) ? 1 : -1);
        if (_show) hint = (_c.tongue_held && _p.serve_t < SNOW_SCOOP + SNOW_TOSS - 2) ? _o.up : _o.off;
    };

    /// How long snake _p has to hold the key, if it begins now, to hit the "basket" or the other "snake" (_goal) with
    /// the aim _aim; 0: it can't now.
    static when = function(_p, _goal, _aim)
    {
        // (The aim needs its time, too.)
        for (var _n = max(20, SNOW_SCOOP + 6 + ceil(abs(_aim - _p.aim) / SNOW_AIM)); _n < SNOW_SCOOP + SNOW_TOSS - 4; _n += 2) if (gets(_p, _goal, _aim, _n)) return _n;
        return 0;
    };

    /// True if snake _p's ball gets into the "basket" or to the other "snake", when it begins now and hits it in step
    /// _n of its serve. (As in meets.)
    static gets = function(_p, _goal, _aim, _n)
    {
        var _was_t = _p.serve_t, _was_aim = _p.aim;
        // (Which way the aim comes from decides where in its last step it stops.)
        while (abs(_aim - _p.aim) > SNOW_AIM * 0.6) _p.aim += sign(_aim - _p.aim) * SNOW_AIM;
        _p.serve_t = _n;
        var _b = ball_at(_p), _v = shot(_p);
        _p.serve_t = _was_t;
        _p.aim = _was_aim;
        var _to = snakes[1 - _p.pid], _m = rigs[1 - _p.pid], _l = looks(_m), _mid = SNOW_W / 2, _at = play_t + _n - 1;
        var _x = _b[0], _y = _b[1], _vx = _v[0], _vy = _v[1];
        for (var _i = 0; _i < 240; _i++)
        {
            var _ox = _x, _oy = _y;
            _vy += SNOW_FALL;
            _x += _vx;
            _y += _vy;
            if ((_ox - _mid) * _p.side < 0 && (_x - _mid) * _p.side >= 0 && _y > SNOW_NET_TOP - 12) return false;
            if ((_x - _mid) * _p.side < 0) continue;
            if (point_distance(_x, _y, _to.x, _to.y - 3) < ((_goal == "snake") ? 14 : 44)) return _goal == "snake";
            if (_y > SNOW_FLOOR - 6) return false;
            if (_goal != "basket" || abs(_x - _m.x) > 60) continue;
            var _y1 = basket_y(_at + _i - 1), _y2 = basket_y(_at + _i);
            var _s1 = (_ox - _m.x) * _l[0] + (_oy - _y1) * _l[1], _s2 = (_x - _m.x) * _l[0] + (_y - _y2) * _l[1];
            if (_s1 <= 0 || _s2 > 0) continue;
            var _q = _s1 / (_s1 - _s2);
            return point_distance(lerp(_ox, _x, _q), lerp(_oy, _y, _q), _m.x, lerp(_y1, _y2, _q)) < SNOW_RING * 0.7;
        }
        return false;
    };

    /// Snake _p gets in the way of the other one's snowball, and parries it. (_stay: without a jump.)
    static guard = function(_p, _c, _stay = false)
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
        if (!_stay && _p.ground && _up > 20 && _n <= _j + _early) { _c.jump_pressed = _p.vy == 0; _c.jump_held = true; }
        else if (!_p.ground) _c.jump_held = _p.y > _y;
        if (_n <= _early && _p.parry_t == 0 && _p.parry_cd == 0) _c.parry = true;
    };
}
