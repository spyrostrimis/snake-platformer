/// BEST SERVED COLD: the snowball duel of the HISS-MAS GAMES (see scr_xmas_games), for two snakes on one PC,
/// online (see scr_xmas_snow_net) or against the computer (see scr_xmas_snow_cpu), on one screen, with a net between them, like tennis.
///
/// Behind each snake stands a machine: a basket of net that goes up and down a mast, and over them a crate full of
/// snow on a rail, with two doors under it that only a plank keeps shut. A snowball in the basket turns its ring a
/// bit more from upright to flat, shakes the crate and cracks the plank. The SNOW_FILL-th one breaks it: the
/// doors open, and all that snow buries the snake in front of it, up to its hat. So each snake aims at the
/// basket behind the other one, and guards its own.
///
/// A snake serves with its tail: Tongue makes a snowball and tosses it up, and letting go of Tongue hits it. The
/// longer that takes, the harder the hit (as with the snowball cannons): at once, it only gets to the net; at its
/// hardest it flies over the basket. Left / Right turn the aim meanwhile. Too late, and the ball falls down. There's
/// no new snowball before the last one has landed. It serves on the ground only: a jump lets the ball fall, as
/// a parry does.
///
/// The snakes run as in the levels (the numbers are those of obj_player), but they jump once, and higher for as long
/// as Jump is held: letting go starts the fall. A snowball that hits a snake doesn't get to the basket, but the
/// snake is snow-blind: snow covers its side of the screen, all but the basket, and it can't serve. Another hit
/// meanwhile makes that longer. Parry breaks a snowball without all that, from any side; it isn't sent back.
///
/// The whole game is one struct, obj_game.xmas.duel (HissSnow), played while obj_game's state is "xsnow". Like the
/// others, nothing of it is in a room. Things are placed in units of 960 x 540, the whole screen.
#macro SNOW_W 960
#macro SNOW_H 540
#macro SNOW_FLOOR 490           // the ground's y
#macro SNOW_NET_TOP 318         // the net in the middle: its top
#macro SNOW_MAST 34             // the masts are this far from the screen's sides...
#macro SNOW_BASKET 84           // ... the baskets' middles this far...
#macro SNOW_BACK 132            // ... the snakes get this near to them...
#macro SNOW_FRONT 32            // ... and this near to the net
#macro SNOW_RAIL 156            // the rail with the crates
#macro SNOW_CRATE 156           // where a crate waits, from the screen's side
#macro SNOW_FILL 6              // snowballs in a basket that open the doors
#macro SNOW_RING 30             // half as wide as the basket's ring
#macro SNOW_RIM 8               // this near past its edge, a snowball breaks on the ring
#macro SNOW_LOW 430             // the basket goes from just over a snake's head...
#macro SNOW_HIGH 246            // ... to as high as a jump gets...
#macro SNOW_ROUND 400           // ... and back, in so many steps
#macro SNOW_TILT 8              // how far the ring is from upright at the start (90: flat)
#macro SNOW_SCOOP 8             // serving: steps the tail takes to make a snowball...
#macro SNOW_TOSS 60             // ... steps the ball is in the air...
#macro SNOW_TOSS_UP 94          // ... how high it goes...
#macro SNOW_FULL 48             // ... and steps until the hit is at its hardest
#macro SNOW_MIN 8               // the speed of the weakest hit...
#macro SNOW_MAX 14              // ... and of the hardest
#macro SNOW_FALL 0.22           // how a snowball falls
#macro SNOW_AIM 2.2             // degrees the aim turns in a step
#macro SNOW_AIM_LOW 22          // the flattest aim, and the steepest
#macro SNOW_AIM_HIGH 80
#macro SNOW_LIFT 0.266          // the pull down while a jump is held: at its longest it gets 238 high...
#macro SNOW_DROP 0.45           // ... and else
#macro SNOW_BLIND 300           // steps a snake that was hit sees only snow (5 seconds)...
#macro SNOW_BLIND_MORE 60       // ... and how many more for each hit meanwhile (1 second)...
#macro SNOW_SLIDE 20            // ... of which the snow slides off in the last ones...
#macro SNOW_CLEAR 90            // ... and steps after it until it can be blinded again

/// Starts a duel (obj_game), from its card (_learn: first it shows how it's played) or for a rematch.
function xmas_snow_start(_learn = false)
{
    with (obj_game)
    {
        xmas.duel = xmas_cpu_on() ? new HissSnowCpu(character, xmas.cpu) : new HissSnow(character);
        if (_learn) xmas.duel.howto = xmas_snow_howto(character, 0);
        state = "xsnow";
        xmas_games_music();
    }
}

function xmas_snow_free()
{
    xmas_howto_end(obj_game.xmas.duel);
    obj_game.xmas.duel = undefined;
}

/// One step of the state "xsnow" (obj_game). _pause: P, Esc or Start was pressed.
function xmas_snow_step(_menu, _pause)
{
    if (!is_undefined(xmas_event_online())) xmas_snow_net_step(_menu, _pause);
    else xmas_event_step(obj_game.xmas.duel, _menu, _pause, xmas_snow_start, xmas_snow_free);
}

/// Draws the duel over the whole screen (obj_game's Draw GUI, 640 x 360).
function xmas_snow_draw() { if (!xmas_howto_draw(obj_game.xmas.duel)) obj_game.xmas.duel.draw(); }

/// A duel. _first: player 1's snake (0 Peto, 1 Sockee), on the left. (Against the computer the other one is Veto.)
function HissSnow(_first) : HissEvent() constructor
{
    text_size = 1;              // how big the snakes' names and words are
    dots = 30;                  // how many steps of a serve's flight are shown
    play_t = 0;                 // steps played: where the baskets are
    end_t = 0;                  // steps since a basket was full
    drop_t = 0;                 // ... and since the plank broke (0: not yet)
    shake = 0;
    balls = [];                 // snowballs on their way: { pid (whose), x, y, vx, vy, ang, served, at (its play_t) }
    chunks = [];                // the falling snow of the end: { x, y, vx, vy, r }
    halves = [];                // the broken plank: { x, y, vx, vy, ang, turn, left }
    net = { t: 0, y: 0, dir: 1 };       // the net in the middle swings: steps left, where it was hit, which way
    goal_text = "Fill the basket behind your rival with snowballs, and guard your own!";
    snakes = [];
    rigs = [];                  // the machine behind each snake
    for (var _i = 0; _i < 2; _i++)
    {
        var _s = (_i == 0) ? 1 : -1;
        var _p =
        {
            pid: _i, who: (_i == 0) ? _first : xmas_second_snake(_first),
            side: _s,                               // the way to the net: 1 right, -1 left
            x: SNOW_W / 2 - _s * 230, y: SNOW_FLOOR - 12, vx: 0, vy: 0,
            facing: _s, ground: true, coyote: 0, buffer: 0, blink: 0,
            lift: false,                            // going up, with Jump still held
            serve_t: 0, let_go: false,              // steps since it began to serve (0: it doesn't); Tongue was let go
            aim: 50,                                // degrees over the ground; it stays from one serve to the next
            hit_t: 0, hit_x: 0, hit_y: 0,           // steps left of the hit, and where the ball was
            parry_t: 0, parry_cd: 0, parry_air: false, parry_safe: 0, parry_flash: 0, parried: false,
            blind_t: 0, clear_t: 0,                 // steps of snow left, then safe from more
            cover: 0,                               // how much of the snow is on the screen (0 to 1)
            buried: 0,                              // how much of the heap is on it (0 to 1)
            segs: [],
            note: "", note_t: 0, note_col: c_white,
        };
        for (var _k = 1; _k <= 5; _k++) array_push(_p.segs, [_p.x - _s * _k * 11, _p.y + 4]);
        array_push(snakes, _p);
        array_push(rigs,
        {
            pid: _i, side: _s,
            x: from_side(_i, SNOW_BASKET), y: SNOW_LOW,
            n: 0,                                   // snowballs in the basket
            tilt: SNOW_TILT, glow: 0, shake: 0,
            crate: from_side(_i, SNOW_CRATE),       // its crate's x
            snow: 1, door: 0,                       // how full the crate is; how far its doors are open, in degrees
        });
    }

    /// The x that is _far from player _pid's side of the screen.
    static from_side = function(_pid, _far) { return (_pid == 0) ? _far : SNOW_W - _far; };

    static key_set = function(_p) { return control_set(_p.pid, 2); };
    static controls = function(_p) { return read_controls(_p.pid, 2); };

    static chime = function(_name) { xmas_sfx(_name); };
    static award = function(_who) { xmas_games_won(_who); };
    static tally = function() { return undefined; };     // the score on the results, if it isn't Peto's and Sockee's cups

    static tell = function(_p, _text, _col = c_white, _time = 60) { _p.note = _text; _p.note_t = _time; _p.note_col = _col; };

    // ---------- Playing ----------

    static step = function()
    {
        t++;
        if (phase == "ready")
        {
            if (t == 30 || t == 80 || t == 130) sound("select");
            if (t == 180)
            {
                phase = "go";
                t = 0;
                sound("flag");
                for (var _i = 0; _i < 2; _i++) tell(snakes[_i], "GO!", make_colour_rgb(160, 255, 140), 50);
            }
        }
        if (shake > 0) shake--;
        if (net.t > 0) net.t--;
        for (var _i = 0; _i < 2; _i++) move_rig(rigs[_i]);
        for (var _i = 0; _i < 2; _i++) move(snakes[_i]);
        // (They take turns to go first, so neither has the better chance if both baskets fill in the same step.)
        if (winner < 0) for (var _k = 0; _k < 2; _k++) move_balls((_k + t) mod 2);
        else step_end();
        move_bits();
    };

    /// How high the baskets are after _t steps of play. (They go on together, as high as each other.)
    static basket_y = function(_t) { return lerp(SNOW_LOW, SNOW_HIGH, 0.5 - 0.5 * dcos(_t * 360 / SNOW_ROUND)); };

    static move_rig = function(_m)
    {
        if (phase == "go" && winner < 0)
        {
            if (_m.pid == 0) play_t++;
            _m.y = basket_y(play_t);
        }
        _m.tilt = approach(_m.tilt, lerp(SNOW_TILT, 90, _m.n / SNOW_FILL), 1);
        if (_m.glow > 0) _m.glow--;
        if (_m.shake > 0)
        {
            _m.shake--;
            // (Some snow gets out between the doors.)
            if (_m.shake mod 4 == 0) puff(_m.crate + random_range(-40, 40), SNOW_RAIL + 14, 1, c_white, 1);
        }
    };

    /// Which way the ring of basket _m looks, as a vector: towards the net at first, up in the end.
    static looks = function(_m) { return [_m.side * dcos(_m.tilt), -dsin(_m.tilt)]; };

    /// One step of snake _p.
    static move = function(_p)
    {
        var _in = controls(_p);
        var _playing = phase == "go" && winner < 0;
        if (_p.note_t > 0) _p.note_t--;
        if (_p.blink > 0) _p.blink--; else if (irandom(180) == 0) _p.blink = 8;
        if (_p.hit_t > 0) _p.hit_t--;
        if (_p.clear_t > 0) _p.clear_t--;
        if (_p.blind_t > 0 && --_p.blind_t == 0) { _p.clear_t = SNOW_CLEAR; tell(_p, "I CAN SEE!", make_colour_rgb(190, 230, 255), 50); }
        _p.cover = (_p.blind_t > 0) ? min(1, _p.cover + 0.25) : 0;
        // (Hit while it was serving.)
        if (_p.blind_t > 0 && _p.serve_t > 0) drop_ball(_p);

        parry(_p, _playing && _in.parry);
        var _still = _p.parry_t > 0;
        if (_playing && !_still) serve(_p, _in);

        // Running. (Not while it serves: Left and Right aim then.)
        var _dir = (_playing && !_still && _p.serve_t == 0) ? _in.right - _in.left : 0;
        if (_dir != 0)
        {
            _p.vx = clamp(_p.vx + _dir * 0.35 * (_p.ground ? 1 : 0.7), -3.3, 3.3);
            _p.facing = _dir;
        }
        else if (_p.ground) _p.vx = approach(_p.vx, 0, 0.4);

        // Jumping: up for as long as Jump is held.
        if (_p.lift && (!_playing || !_in.jump_held || _p.vy >= 0)) { _p.lift = false; _p.vy = max(_p.vy, -2); }
        if (_p.ground) { _p.coyote = 6; _p.parry_air = false; } else if (_p.coyote > 0) _p.coyote--;
        if (_playing && !_still && _in.jump_pressed) _p.buffer = 6; else if (_p.buffer > 0) _p.buffer--;
        if (_p.buffer > 0 && _p.coyote > 0)
        {
            if (_p.serve_t > 0) drop_ball(_p);
            _p.vy = -11.4;
            _p.lift = true;
            _p.buffer = 0;
            _p.coyote = 0;
            sound("jump");
            puff(_p.x, _p.y + 12, 4, c_white, 1.4);
        }
        // (The winner hops for joy.)
        if (winner == _p.pid && _p.ground) { _p.vy = -6; _p.facing = _p.side; }

        // Moving. (Parrying it stops, and in the air it hangs there.)
        pull(_p);
        if (_still) { _p.vx = 0; _p.vy = 0; _p.buffer = 0; _p.lift = false; }
        _p.x += _p.vx;
        var _x1 = min(from_side(_p.pid, SNOW_BACK), SNOW_W / 2 - _p.side * SNOW_FRONT), _x2 = max(from_side(_p.pid, SNOW_BACK), SNOW_W / 2 - _p.side * SNOW_FRONT);
        if (_p.x < _x1 || _p.x > _x2) { _p.x = clamp(_p.x, _x1, _x2); _p.vx = 0; }
        _p.y += _p.vy;
        var _was_air = !_p.ground, _fall = _p.vy;
        _p.ground = _p.y >= SNOW_FLOOR - 12;
        if (_p.ground)
        {
            _p.y = SNOW_FLOOR - 12;
            _p.vy = 0;
            if (_was_air && _fall > 4) puff(_p.x, SNOW_FLOOR, 5, c_white, 1.6);
        }
        body(_p);
    };

    /// The pull down on snake _p, for one step.
    static pull = function(_p) { _p.vy = min(_p.vy + (_p.lift ? SNOW_LIFT : SNOW_DROP), 9); };

    /// The parry, as in the levels (see obj_player), but the shield counts from every side, and sends nothing back.
    static parry = function(_p, _press)
    {
        if (_p.parry_cd > 0) _p.parry_cd--;
        if (_p.parry_safe > 0) _p.parry_safe--;
        if (_p.parry_flash > 0) _p.parry_flash--;
        if (_p.parry_t > 0)
        {
            _p.parry_t++;
            if (_p.parry_t == PARRY_WIND + 1) sound("guard");
            if (_p.parry_t > PARRY_WIND + PARRY_TIME)
            {
                _p.parry_t = 0;
                _p.parry_cd = PARRY_CD;
                if (_p.parried) _p.parry_safe = PARRY_SAFE;
                _p.parried = false;
            }
        }
        if (!_press || _p.parry_t > 0 || _p.parry_cd > 0 || (!_p.ground && _p.parry_air)) return;
        _p.parry_t = 1;
        _p.parried = false;
        if (!_p.ground) _p.parry_air = true;
        // (A ball it was serving is let fall.)
        if (_p.serve_t > 0) drop_ball(_p);
        _p.hit_t = 0;
    };

    static shield_up = function(_p) { return _p.parry_t > PARRY_WIND; };

    // ---------- Serving ----------

    /// True while a snowball of player _pid's is still flying.
    static has_ball = function(_pid)
    {
        for (var _i = 0; _i < array_length(balls); _i++) if (balls[_i].pid == _pid) return true;
        return false;
    };

    static serve = function(_p, _in)
    {
        if (_p.serve_t == 0)
        {
            // (Only on the ground, not about to jump, and with no snow in its face.)
            if (!_in.tongue || !_p.ground || _in.jump_pressed || _p.buffer > 0 || _p.blind_t > 0 || has_ball(_p.pid)) return;
            _p.serve_t = 1;
            _p.let_go = false;
            _p.facing = _p.side;
            _p.hit_t = 0;
            chime("scrape");
            return;
        }
        _p.serve_t++;
        if (_p.serve_t == SNOW_SCOOP) sound("throw_");
        if (_p.serve_t < SNOW_SCOOP) puff(_p.x - _p.side * 38, SNOW_FLOOR - 2, 1, c_white, 1.6);
        // Towards the net is flatter, away from it is steeper.
        _p.aim = clamp(_p.aim - (_in.right - _in.left) * _p.side * SNOW_AIM, SNOW_AIM_LOW, SNOW_AIM_HIGH);
        if (!_in.tongue_held) _p.let_go = true;
        if (_p.let_go && _p.serve_t > SNOW_SCOOP + 1) strike(_p);
        else if (_p.serve_t >= SNOW_SCOOP + SNOW_TOSS)
        {
            drop_ball(_p);
            sound("wrong");
            tell(_p, "TOO LATE!", make_colour_rgb(255, 170, 120));
        }
    };

    /// How hard snake _p would hit now: 0 to 1.
    static strength = function(_p) { return clamp((_p.serve_t - SNOW_SCOOP - 2) / SNOW_FULL, 0, 1); };

    /// Where the ball is that snake _p serves: [x, y, size]. It starts at the tail, behind it, and goes up in front.
    static ball_at = function(_p)
    {
        if (_p.serve_t <= SNOW_SCOOP) return [_p.x - _p.side * 40, _p.y + 5, _p.serve_t / SNOW_SCOOP];
        var _q = (_p.serve_t - SNOW_SCOOP) / SNOW_TOSS;
        return [_p.x + _p.side * lerp(-40, 14, min(1, _q * 2)), _p.y + 5 - 4 * SNOW_TOSS_UP * _q * (1 - _q), 1];
    };

    /// The speed the ball gets from a hit now. (How far it flies grows evenly with the strength.)
    static shot = function(_p)
    {
        var _v = sqrt(lerp(sqr(SNOW_MIN), sqr(SNOW_MAX), strength(_p)));
        return [_p.side * dcos(_p.aim) * _v, -dsin(_p.aim) * _v];
    };

    /// The tail hits the ball.
    static strike = function(_p)
    {
        var _b = ball_at(_p), _v = shot(_p), _hard = strength(_p);
        launch(_p, _b[0], _b[1], _v[0], _v[1], true);
        _p.hit_t = 14;
        _p.hit_x = _b[0] - _p.x;
        _p.hit_y = _b[1] - _p.y;
        _p.serve_t = 0;
        puff(_b[0], _b[1], 5 + round(_hard * 9), c_white, 1.6 + _hard * 1.6);
        sound("whip");
        if (_hard > 0.3) sound("snap");
    };

    /// The ball that snake _p was serving falls down.
    static drop_ball = function(_p)
    {
        var _b = ball_at(_p);
        launch(_p, _b[0], _b[1], 0, 2, false);
        _p.serve_t = 0;
    };

    /// A snowball of snake _p's starts to fly. _served: with a hit, not just let fall.
    static launch = function(_p, _x, _y, _vx, _vy, _served)
    {
        array_push(balls, { pid: _p.pid, x: _x, y: _y, vx: _vx, vy: _vy, ang: 0, served: _served, at: play_t - 1 });
    };

    // ---------- The snowballs ----------

    static move_balls = function(_pid)
    {
        for (var _i = array_length(balls) - 1; _i >= 0; _i--)
        {
            if (balls[_i].pid != _pid || !fly(balls[_i])) continue;
            if (winner >= 0) return;            // (that one won: they are all gone)
            array_delete(balls, _i, 1);
        }
    };

    /// One step of snowball _b. True if it has landed somewhere.
    static fly = function(_b)
    {
        var _x = _b.x, _y = _b.y;
        _b.at++;
        _b.vy += SNOW_FALL;
        _b.x += _b.vx;
        _b.y += _b.vy;
        _b.ang -= _b.vx * 3;
        if (_b.served && t mod 3 == 0) puff(_b.x, _b.y, 1, c_white, 0.6);
        return meets(_b, _x, _y);
    };

    /// True if snowball _b, on its way from (_x, _y), has landed somewhere.
    static meets = function(_b, _x, _y)
    {
        var _by = snakes[_b.pid], _to = snakes[1 - _b.pid], _m = rigs[1 - _b.pid], _mid = SNOW_W / 2;

        // The net in the middle.
        if ((_x - _mid) * _by.side < 0 && (_b.x - _mid) * _by.side >= 0)
        {
            var _at = lerp(_y, _b.y, (_mid - _x) / (_b.x - _x));
            if (_at > SNOW_NET_TOP - 4)
            {
                net.t = 40;
                net.y = _at;
                net.dir = _by.side;
                puff(_mid, _at, 14, c_white, 2);
                sound("squelch");
                tell(_by, "IN THE NET!", make_colour_rgb(255, 170, 120));
                return true;
            }
        }

        if (_b.served && touches(_b, _to)) return true;

        // The basket: through its ring from the side it looks to. (Where the ring was, and where it is now.)
        var _n = looks(_m), _y1 = basket_y(_b.at - 1), _y2 = basket_y(_b.at);
        var _s1 = (_x - _m.x) * _n[0] + (_y - _y1) * _n[1], _s2 = (_b.x - _m.x) * _n[0] + (_b.y - _y2) * _n[1];
        if (_s1 > 0 && _s2 <= 0)
        {
            var _q = _s1 / (_s1 - _s2);
            var _off = point_distance(lerp(_x, _b.x, _q), lerp(_y, _b.y, _q), _m.x, lerp(_y1, _y2, _q));
            if (_off <= SNOW_RING) return caught(_b, _by, _m);
            if (_off <= SNOW_RING + SNOW_RIM)
            {
                puff(_b.x, _b.y, 14, c_white, 2.6);
                sound("clank");
                tell(_by, "SO CLOSE!", make_colour_rgb(255, 230, 120));
                return true;
            }
        }

        // The mast, the ground, or out of the screen.
        var _mast = from_side(_m.pid, SNOW_MAST);
        if ((_x - _mast) * _by.side < 0 && (_b.x - _mast) * _by.side >= -9 && _b.y > SNOW_FLOOR - 376)
        {
            puff(_b.x, _b.y, 14, c_white, 2.4);
            sound("bonk");
            return true;
        }
        if (_b.y > SNOW_FLOOR - 6)
        {
            puff(_b.x, SNOW_FLOOR - 4, 12, c_white, 2.2);
            sound("splash");
            return true;
        }
        if (_b.x < -30 || _b.x > SNOW_W + 30) { tell(_by, "TOO FAR!", make_colour_rgb(255, 170, 120)); return true; }
        return false;
    };

    /// True if snowball _b has got to the other snake, _to: to its shield, or to itself.
    static touches = function(_b, _to)
    {
        var _d = point_distance(_b.x, _b.y, _to.x, _to.y - 3);
        if (shield_up(_to) && _d < 42) { block(_to, _b); return true; }
        if (_d >= 24) return false;
        struck(_to, _b, _to.parry_safe == 0 && _to.clear_t == 0);
        return true;
    };

    /// Snowball _b breaks on snake _p itself. _blinds: it can be blinded now.
    static struck = function(_p, _b, _blinds)
    {
        puff(_b.x, _b.y, 20, c_white, 3);
        if (!_blinds) { sound("splash"); return; }
        blind(_p);
        tell(snakes[_b.pid], "BULLSEYE!", make_colour_rgb(160, 255, 140));
    };

    /// Snowball _b, snake _p's, falls into basket _m. True: then it's gone.
    static caught = function(_b, _p, _m) { score_ball(_p, _m); return true; };

    /// Snowball _b breaks on snake _p's shield.
    static block = function(_p, _b)
    {
        _p.parried = true;
        _p.parry_flash = 8;
        puff(_b.x, _b.y, 16, make_colour_rgb(200, 240, 255), 3);
        sound("parry");
        tell(_p, "BLOCKED!", make_colour_rgb(190, 230, 255), 45);
    };

    /// Snow in snake _p's face, and over its side of the screen; or more of it, if it's there already.
    static blind = function(_p)
    {
        var _more = _p.blind_t > 0;
        _p.blind_t = _more ? _p.blind_t + SNOW_BLIND_MORE : SNOW_BLIND;
        sound("splash");
        sound("squelch");
        tell(_p, _more ? "+1 SECOND!" : "SNOW-BLIND!", make_colour_rgb(60, 90, 160), 80);
    };

    /// A snowball of snake _p's is in basket _m.
    static score_ball = function(_p, _m)
    {
        _m.n++;
        _m.glow = 40;
        _m.shake = 45;
        puff(_m.x, _m.y, 18, make_colour_rgb(255, 230, 120), 3);
        chime("jingle");
        sound("smash");
        tell(_p, (_m.n >= SNOW_FILL) ? "FULL!" : ((_m.n == SNOW_FILL - 1) ? "ONE MORE!" : "GOT IT!"), make_colour_rgb(255, 230, 120), 70);
        if (_m.n < SNOW_FILL) { tell(snakes[_m.pid], (_m.n == SNOW_FILL - 1) ? "IT'S BREAKING!" : "CRACK!", make_colour_rgb(255, 150, 130), 50); return; }
        full(_p, _m);
    };

    /// Basket _m is full: snake _p has won.
    static full = function(_p, _m)
    {
        winner = _p.pid;
        balls = [];
        for (var _i = 0; _i < 2; _i++)
        {
            snakes[_i].serve_t = 0;
            snakes[_i].parry_t = 0;
            snakes[_i].blind_t = min(snakes[_i].blind_t, SNOW_SLIDE);
        }
        tell(snakes[_m.pid], "UH-OH!", make_colour_rgb(255, 150, 130), 110);
        sound("boss_win");
    };

    // ---------- The end: all the snow comes down ----------

    static step_end = function()
    {
        end_t++;
        var _p = snakes[1 - winner], _m = rigs[1 - winner];
        for (var _i = array_length(chunks) - 1; _i >= 0; _i--)
        {
            var _c = chunks[_i];
            _c.vy += 0.5;
            _c.x += _c.vx;
            _c.y += _c.vy;
            if (_c.y < SNOW_FLOOR - 6 - _p.buried * max(0, 60 - abs(_c.x - _p.x))) continue;
            puff(_c.x, _c.y, 2, c_white, 2.4);
            array_delete(chunks, _i, 1);
        }
        for (var _i = array_length(halves) - 1; _i >= 0; _i--)
        {
            var _h = halves[_i];
            _h.vy += 0.4;
            _h.x += _h.vx;
            _h.y += _h.vy;
            _h.ang += _h.turn;
            if (_h.y > SNOW_FLOOR - 4) array_delete(halves, _i, 1);
        }

        if (drop_t == 0)
        {
            // The crate rolls to right over the snake, and there the plank breaks.
            _p.facing = sign(_m.crate - _p.x) == 0 ? _p.side : sign(_m.crate - _p.x);
            if (end_t == 24) sound("charge");
            if (end_t > 24) { _m.crate = approach(_m.crate, _p.x, 8); _m.shake = max(_m.shake, 6); }
            if (end_t < 66 || _m.crate != _p.x || !_p.ground) return;
            drop_t = 1;
            sound("smash");
            sound("bonk");
            for (var _k = 0; _k < 2; _k++) array_push(halves, { x: _m.crate - 46 + _k * 46, y: SNOW_RAIL + 12, vx: (_k * 2 - 1) * 3.4, vy: -3, ang: 0, turn: (_k * 2 - 1) * -9, left: _k == 0 });
            return;
        }
        drop_t++;
        _m.door = min(96, _m.door + 13);
        if (drop_t > 4) _m.snow = max(0, _m.snow - 0.03);
        if (_m.snow > 0) repeat (4) array_push(chunks, { x: _m.crate + random_range(-46, 46), y: SNOW_RAIL + random_range(4, 24), vx: random_range(-0.7, 0.7), vy: random_range(3, 7), r: random_range(6, 17) });
        if (drop_t == 26) { shake = 26; chime("boom"); sound("splash"); puff(_p.x, SNOW_FLOOR - 20, 50, c_white, 6); }
        if (drop_t >= 26) _p.buried = min(1, _p.buried + 0.05);
        if (drop_t == 62) sound("pop");
        // Sparks for the winner.
        if (drop_t > 50 && drop_t mod 14 == 0) puff(snakes[winner].x + random_range(-90, 90), random_range(200, 380), 16, make_colour_hsv(irandom(255), 170, 255), 4);
        if (drop_t < 190) return;
        phase = "over";
        award(snakes[winner].who);
    };

    // ---------- The body ----------

    /// The body follows like a rope and lies on the ground (as update_body in obj_player), but the tail is a hand
    /// and a racket while it serves, and a shield while it parries.
    static body = function(_p)
    {
        var _n = array_length(_p.segs);
        if (_p.parry_t > 0)
        {
            var _k = shield_up(_p) ? 1 : 1 / max(1, PARRY_WIND + 1 - _p.parry_t);
            for (var _i = 0; _i < _n; _i++)
            {
                var _a = ((_p.facing > 0) ? 0 : 180) - _p.facing * (65 - 130 * _i / (_n - 1)), _s = _p.segs[_i];
                _s[@ 0] = lerp(_s[0], _p.x + lengthdir_x(24, _a), _k);
                _s[@ 1] = lerp(_s[1], _p.y - 4 + lengthdir_y(24, _a), _k);
            }
            return;
        }
        if (_p.serve_t > 0 || _p.hit_t > 5)
        {
            // Where the tail's tip goes, and how it bends on the way there; from the snake, forwards and down.
            var _f = _p.side, _tx = -40, _ty = 6, _bx = -30, _by = 12, _q = 0.5;
            if (_p.hit_t > 10) { _tx = _p.hit_x * _f; _ty = _p.hit_y + 8; _bx = -34; _by = _p.hit_y * 0.6; _q = 0.85; }
            else if (_p.hit_t > 0) { _tx = 46; _ty = -14; _bx = 6; _by = -64; _q = 0.6; }
            else if (_p.serve_t > SNOW_SCOOP)
            {
                // Tossed: a flick up, then it swings back for the hit, further and further.
                var _w = strength(_p);
                _tx = -34 - 14 * _w + ((_w >= 1) ? sin(t * 1.4) * 2 : 0);
                _ty = -26 - 12 * _w;
                _bx = -44;
                _by = 6;
                _q = 0.35;
            }
            var _nx = _p.x - _p.facing * 9, _ny = _p.y + 5;
            for (var _i = 0; _i < _n; _i++)
            {
                var _u = (_i + 1) / _n, _s = _p.segs[_i];
                var _x = sqr(1 - _u) * _nx + 2 * _u * (1 - _u) * (_p.x + _bx * _f) + sqr(_u) * (_p.x + _tx * _f);
                var _y = sqr(1 - _u) * _ny + 2 * _u * (1 - _u) * (_p.y + _by) + sqr(_u) * (_p.y + _ty);
                _s[@ 0] = lerp(_s[0], _x, _q);
                _s[@ 1] = min(lerp(_s[1], _y, _q), SNOW_FLOOR - 5);
            }
            return;
        }
        var _px = _p.x - _p.facing * 9, _py = _p.y + 5;
        for (var _i = 0; _i < _n; _i++)
        {
            var _s = _p.segs[_i], _r = (_i == _n - 1) ? 5 : 8;
            _s[@ 1] = min(_s[1] + 2.2, SNOW_FLOOR - _r);
            var _d = point_distance(_px, _py, _s[0], _s[1]);
            if (_d > 11)
            {
                _s[@ 0] = _px + (_s[0] - _px) / _d * 11;
                _s[@ 1] = _py + (_s[1] - _py) / _d * 11;
            }
            _px = _s[0];
            _py = _s[1];
        }
    };

    // ---------- Drawing ----------

    /// The duel itself, without the scores and the menus (640 x 360).
    static draw_world = function()
    {
        var _m = matrix_get(matrix_world), _s = 640 / SNOW_W;
        var _ox = (shake > 0 && !paused) ? random_range(-1, 1) * shake * 0.12 : 0, _oy = (shake > 0 && !paused) ? random_range(-1, 1) * shake * 0.12 : 0;
        matrix_set(matrix_world, matrix_multiply(matrix_build(_ox, _oy, 0, 0, 0, 0, _s, _s, 1), _m));
        draw_back();
        draw_rail();
        for (var _i = 0; _i < 2; _i++) draw_rig(rigs[_i]);
        draw_net();
        for (var _i = 0; _i < 2; _i++) draw_snake(snakes[_i]);
        for (var _i = 0; _i < array_length(balls); _i++) draw_ball(balls[_i]);
        draw_end();
        for (var _i = 0; _i < array_length(bits); _i++)
        {
            var _b = bits[_i];
            draw_set_colour(_b.col);
            draw_set_alpha(_b.life / _b.full);
            draw_circle(_b.x, _b.y, _b.size, false);
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
        for (var _i = 0; _i < 2; _i++) if (covered(snakes[_i])) draw_cover(snakes[_i]);
        for (var _i = 0; _i < 2; _i++) draw_note(snakes[_i]);
        matrix_set(matrix_world, _m);
    };

    static draw = function()
    {
        draw_world();
        if (phase == "over") { draw_over(); return; }
        for (var _i = 0; _i < 2; _i++) draw_score(snakes[_i]);
        if (paused) { draw_paused(); return; }
        if (phase == "ready")
        {
            draw_set_colour(c_black);
            draw_set_alpha(0.55);
            draw_roundrect_ext(96, 112, 544, 246, 20, 20, false);
            draw_set_alpha(1);
            draw_set_colour(c_white);
            draw_ready();
            hud_text(320, 122, "BEST SERVED COLD", 0.55, fa_center, make_colour_rgb(160, 255, 200));
            body_text(320, 226, goal_text, c_white, fa_center);
        }
        else if (drop_t > 60) xmas_rainbow_text(320, 96, "SNOWED UNDER!", 1.1);
    };

    /// The night, the mountains, some trees, and the snowy ground.
    static draw_back = function()
    {
        var _c1 = make_colour_rgb(12, 15, 48), _c2 = make_colour_rgb(50, 66, 146);
        draw_rectangle_colour(-8, -8, SNOW_W + 8, SNOW_H + 8, _c1, _c1, _c2, _c2, false);
        for (var _i = 0; _i < 60; _i++)
        {
            draw_set_alpha(0.25 + 0.4 * abs(sin(t * 0.02 + _i * 1.7)));
            draw_set_colour((_i mod 5 == 0) ? make_colour_rgb(255, 230, 170) : c_white);
            draw_circle((_i * 97.3) mod SNOW_W, (_i * 53.7) mod 300, (_i mod 7 == 0) ? 1.8 : 1, false);
        }
        draw_set_alpha(1);
        var _dim = make_colour_rgb(108, 118, 176);
        draw_sprite_ext(spr_xmas_bg_far, 0, -30, 268, 1, 1, 0, _dim, 1);
        draw_sprite_ext(spr_xmas_bg_near, 0, -30, 330, 1, 1, 0, _dim, 1);
        static _trees = [[176, 0.95], [262, 0.7], [372, 1.05], [588, 0.9], [676, 1.1], [790, 0.75]];
        for (var _i = 0; _i < array_length(_trees); _i++) draw_sprite_ext(spr_xmas_pine, 0, _trees[_i][0], SNOW_FLOOR + 3, _trees[_i][1], _trees[_i][1], 0, make_colour_rgb(120, 132, 186), 1);
        // Snow, falling gently.
        draw_set_colour(c_white);
        draw_set_alpha(0.45);
        for (var _i = 0; _i < 44; _i++) draw_circle((_i * 71.9 + sin(t * 0.01 + _i) * 24 + SNOW_W) mod SNOW_W, (_i * 47.3 + t * (0.4 + (_i mod 4) * 0.15)) mod SNOW_FLOOR, 1 + (_i mod 3) * 0.6, false);
        draw_set_alpha(1);
        for (var _x = 0; _x < SNOW_W; _x += TILE)
        {
            draw_sprite_part(spr_xmas_tiles, 0, 32, 0, TILE, TILE, _x, SNOW_FLOOR);
            draw_sprite_part(spr_xmas_tiles, 0, (_x div TILE mod 2 == 0) ? 64 : 96, 0, TILE, TILE, _x, SNOW_FLOOR + TILE);
        }
    };

    /// The masts, and the rail from one to the other, where the crates roll.
    static draw_rail = function()
    {
        for (var _i = 0; _i < 2; _i++) draw_sprite_ext(spr_xmas_snowmast, 0, from_side(_i, SNOW_MAST), SNOW_FLOOR + 5, 1 - _i * 2, 1, 0, c_white, 1);
        xmas_lights(SNOW_MAST + 10, SNOW_RAIL + 6, SNOW_W / 2, SNOW_RAIL + 6, 12, 14, 4);
        xmas_lights(SNOW_W / 2, SNOW_RAIL + 6, SNOW_W - SNOW_MAST - 10, SNOW_RAIL + 6, 12, 14, 4);
        draw_set_colour(make_colour_rgb(42, 26, 48));
        draw_roundrect_ext(SNOW_MAST - 14, SNOW_RAIL - 3, SNOW_W - SNOW_MAST + 14, SNOW_RAIL + 7, 6, 6, false);
        draw_set_colour(make_colour_rgb(124, 138, 180));
        draw_rectangle(SNOW_MAST - 11, SNOW_RAIL, SNOW_W - SNOW_MAST + 11, SNOW_RAIL + 4, false);
        draw_set_colour(make_colour_rgb(206, 218, 248));
        draw_rectangle(SNOW_MAST - 11, SNOW_RAIL, SNOW_W - SNOW_MAST + 11, SNOW_RAIL + 1, false);
        draw_set_colour(c_white);
    };

    static draw_rig = function(_m)
    {
        // The crate, its snow, its doors and the plank.
        var _x = _m.crate + ((_m.shake > 0) ? sin(_m.shake * 1.9) * min(4, _m.shake * 0.2) : 0), _y = SNOW_RAIL - 2, _open = _m.door;
        if (_m.snow > 0) draw_sprite_ext(spr_xmas_heap, 0, _x, _y - 42, 0.7, 0.6 * _m.snow, 0, c_white, 1);
        var _sag = (_open == 0) ? _m.n * 0.9 + ((_m.shake > 0) ? abs(sin(_m.shake * 0.8)) * 3 : 0) : _open;
        draw_sprite_ext(spr_xmas_trapdoor, 0, _x - 58, _y + 14, 1, 1, -_sag, c_white, 1);
        draw_sprite_ext(spr_xmas_trapdoor, 0, _x + 58, _y + 14, -1, 1, _sag, c_white, 1);
        draw_sprite(spr_xmas_snowcrate, 0, _x, _y);
        if (drop_t == 0 || _open == 0) draw_sprite_ext(spr_xmas_snowplank, min(_m.n, SNOW_FILL - 1), _x, _y + 24 + _m.n * 0.5, 1, 1, (_m.shake > 0) ? sin(_m.shake * 1.3) * 2 : 0, c_white, 1);

        // The cog on the mast, and the arm to the ring.
        var _n = looks(_m), _dx = _m.side * dsin(_m.tilt), _dy = dcos(_m.tilt), _r = SNOW_RING;     // (d: along the ring, down at first)
        var _cx = from_side(_m.pid, SNOW_MAST), _ax = _m.x - _dx * _r, _ay = _m.y - _dy * _r;
        draw_set_colour(make_colour_rgb(42, 26, 48));
        draw_line_width(_cx, _m.y, _ax, _ay, 8);
        draw_set_colour(make_colour_rgb(169, 182, 222));
        draw_line_width(_cx, _m.y, _ax, _ay, 4);
        draw_set_colour(c_white);
        draw_sprite_ext(spr_xmas_cog, 0, _cx, _m.y, 1, 1, _m.y * 2.4 * _m.side, c_white, 1);

        // The basket: the far half of its ring and its net, the snowballs in it, then the near half.
        var _bx = _m.x - _n[0] * 24, _by = _m.y - _n[1] * 20 + 24 + _m.n;
        draw_mesh(_m, _bx, _by, _n, _dx, _dy, 180);
        static _spots = [[-6, -5], [6, -5], [0, -13], [-9, -16], [9, -17], [0, -24]];
        for (var _i = 0; _i < min(_m.n, SNOW_FILL); _i++) draw_sprite_ext(spr_xmas_snowball, 0, _bx + _spots[_i][0], _by + _spots[_i][1], 0.95, 0.95, _i * 70, c_white, 1);
        draw_mesh(_m, _bx, _by, _n, _dx, _dy, 0);
        if (_m.glow > 0)
        {
            gpu_set_blendmode(bm_add);
            draw_set_alpha(_m.glow / 40);
            draw_circle_colour(_m.x, _m.y, 64, make_colour_rgb(255, 200, 80), c_black, false);
            draw_set_alpha(1);
            gpu_set_blendmode(bm_normal);
        }
    };

    /// Half of a basket (from the angle _from on): its net, down to (_bx, _by), and its ring.
    static draw_mesh = function(_m, _bx, _by, _n, _dx, _dy, _from)
    {
        var _old = undefined, _r = SNOW_RING, _rope = (_from == 0) ? make_colour_rgb(236, 226, 200) : make_colour_rgb(150, 146, 170);
        draw_set_colour(_rope);
        for (var _i = 0; _i <= 6; _i++)
        {
            // One rope, from the ring to the bottom, bulging out on its way.
            var _a = _from + _i * 30, _c = dcos(_a) * _r, _s = dsin(_a) * _r * 0.3, _line = [];
            for (var _k = 0; _k <= 4; _k++)
            {
                var _q = _k / 4, _w = (1 - _q * _q) + 0.2 * _q;
                array_push(_line, [lerp(_m.x, _bx, _q) + (_dx * _c - _n[0] * _s) * _w + dcos(_a) * 5 * _q, lerp(_m.y, _by, _q) + (_dy * _c - _n[1] * _s) * _w]);
            }
            for (var _k = 1; _k <= 4; _k++) draw_line_width(_line[_k - 1][0], _line[_k - 1][1], _line[_k][0], _line[_k][1], 1.3);
            if (!is_undefined(_old)) for (var _k = 1; _k <= 4; _k++) draw_line_width(_old[_k][0], _old[_k][1], _line[_k][0], _line[_k][1], 1.3);
            _old = _line;
        }
        for (var _b = 0; _b < 2; _b++)
        {
            draw_set_colour((_b == 0) ? make_colour_rgb(42, 26, 48) : ((_m.glow > 0) ? make_colour_rgb(255, 240, 150) : make_colour_rgb(255, 96, 60)));
            for (var _a = _from; _a < _from + 180; _a += 15)
            {
                var _c1 = dcos(_a) * _r, _s1 = dsin(_a) * _r * 0.3, _c2 = dcos(_a + 15) * _r, _s2 = dsin(_a + 15) * _r * 0.3, _w = (_b == 0) ? 7 : 3.6;
                var _x1 = _m.x + _dx * _c1 - _n[0] * _s1, _y1 = _m.y + _dy * _c1 - _n[1] * _s1;
                draw_line_width(_x1, _y1, _m.x + _dx * _c2 - _n[0] * _s2, _m.y + _dy * _c2 - _n[1] * _s2, _w);
                draw_circle(_x1, _y1, _w / 2 - 0.4, false);
            }
        }
        draw_set_colour(c_white);
    };

    /// The net in the middle, seen a little from the side, between two poles.
    static draw_net = function()
    {
        var _mid = SNOW_W / 2, _high = SNOW_FLOOR - SNOW_NET_TOP, _old = undefined;
        draw_pole(_mid - 11, SNOW_NET_TOP - 10, SNOW_FLOOR - 4);
        for (var _i = 0; _i <= 4; _i++)
        {
            var _u = _i / 4, _line = [];
            for (var _k = 0; _k <= 15; _k++)
            {
                var _y = lerp(SNOW_NET_TOP - 8, SNOW_FLOOR - 8, _k / 15) + _u * 16;
                // (Hit by a snowball it bulges, and swings.)
                var _out = (net.t > 0) ? net.dir * 16 * dcos((40 - net.t) * 22) * net.t / 40 * exp(-sqr((_y - net.y) / 34)) * dsin(180 * (0.2 + _u * 0.6)) : 0;
                array_push(_line, [lerp(_mid - 11, _mid + 11, _u) + _out, _y]);
            }
            draw_set_colour(make_colour_rgb(214, 226, 250));
            for (var _k = 1; _k <= 15; _k++) draw_line_width(_line[_k - 1][0], _line[_k - 1][1], _line[_k][0], _line[_k][1], 1.3);
            if (!is_undefined(_old)) for (var _k = 0; _k <= 15; _k++) draw_line_width(_old[_k][0], _old[_k][1], _line[_k][0], _line[_k][1], (_k == 0) ? 5 : 1.3);
            _old = _line;
        }
        draw_set_colour(c_white);
        draw_pole(_mid + 11, SNOW_NET_TOP + 6, SNOW_FLOOR + 10);
    };

    /// A thin candy-cane pole.
    static draw_pole = function(_x, _y1, _y2)
    {
        draw_set_colour(make_colour_rgb(42, 26, 48));
        draw_roundrect_ext(_x - 5, _y1 - 2, _x + 5, _y2, 6, 6, false);
        draw_set_colour(c_white);
        draw_rectangle(_x - 3, _y1, _x + 3, _y2 - 2, false);
        draw_set_colour(make_colour_rgb(226, 40, 60));
        for (var _y = _y1; _y < _y2 - 12; _y += 14)
        {
            draw_triangle(_x - 3, _y + 5, _x + 3.5, _y, _x + 3.5, _y + 6, false);
            draw_triangle(_x - 3, _y + 5, _x + 3.5, _y + 6, _x - 3, _y + 11, false);
        }
        draw_set_colour(make_colour_rgb(255, 214, 90));
        draw_circle(_x, _y1 - 3, 5, false);
        draw_set_colour(c_white);
    };

    static draw_ball = function(_b)
    {
        if (_b.y > -10) { draw_sprite_ext(spr_xmas_snowball, 0, _b.x, _b.y, 1.25, 1.25, _b.ang, c_white, 1); return; }
        // (Higher than the screen: an arrow shows where.)
        var _s = clamp(1 + _b.y / 500, 0.5, 1);
        draw_triangle(_b.x - 8 * _s, 14, _b.x + 8 * _s, 14, _b.x, 14 - 11 * _s, false);
        draw_sprite_ext(spr_xmas_snowball, 0, _b.x, 26, _s, _s, _b.ang, c_white, 0.9);
    };

    /// Snake _p, as obj_player draws itself.
    static draw_snake = function(_p)
    {
        if (_p.buried >= 0.5) return;
        var _sn = obj_game.xmas.snakes[_p.who], _n = array_length(_p.segs);
        var _moving = abs(_p.vx) > 0.3 && _p.ground, _shield = _p.parry_t > 0;
        var _f = (_p.blink > 0) ? 1 : 0;
        if (winner == _p.pid || _p.hit_t > 0) _f = 2; else if (winner >= 0 || _p.blind_t > 0) _f = 3;
        var _bob = _moving ? sin(t * 0.4) : 0;
        if (_shield) draw_sprite_ext(_sn.head, _f, _p.x, _p.y - 3, _p.facing, 1, 0, c_white, 1);
        for (var _k = _n; _k >= 1; _k--)
        {
            var _q = _p.segs[_k - 1], _tail = _k == _n, _s = 1 - _k / (_n + 2) * 0.45 + (_tail ? 0.2 : 0);
            draw_sprite_ext(_tail ? _sn.tail : _sn.body, 0, _q[0], _q[1] + (_moving ? sin(t * 0.35 + _k * 1.1) * 1.5 : 0), _s, _s, 0, c_white, 1);
        }
        if (!_shield) draw_sprite_ext(_sn.head, _f, _p.x, _p.y - 3 + _bob, _p.facing, 1, (winner >= 0 && winner != _p.pid && _p.ground) ? _p.facing * 14 : 0, c_white, 1);
        // The shield's glow, or the ring of the safe time after it.
        if (shield_up(_p) || (_p.parry_safe > 0 && (t div 3) mod 2 == 0))
        {
            draw_set_colour((_p.parry_flash > 0) ? c_white : make_colour_rgb(170, 230, 255));
            draw_set_alpha((_p.parry_flash > 0) ? 0.9 : 0.55);
            for (var _r = 32; _r < 34; _r += 0.7) draw_circle(_p.x, _p.y - 4, _r, true);
            draw_set_alpha(1);
            draw_set_colour(c_white);
        }
        // Snow on its face.
        if (_p.blind_t > 0) for (var _k = -1; _k <= 1; _k++) draw_circle(_p.x + _p.facing * 6 + _k * 7, _p.y - 7 + abs(_k) * 3, 7, false);
        if (_p.serve_t > 0) draw_serve(_p);
        else if (_p.note_t == 0 && winner < 0) hud_text(_p.x, _p.y - 34 - 16 * text_size, label(_p.pid), 0.42 * text_size, fa_center, _sn.colour);
    };

    /// The ball snake _p serves, the way it would fly now, and how hard the hit would be (as at a snowball cannon).
    static draw_serve = function(_p)
    {
        var _b = ball_at(_p);
        if (_p.serve_t > SNOW_SCOOP)
        {
            var _v = shot(_p), _x = _b[0], _y = _b[1], _vy = _v[1];
            for (var _i = 1; _i <= dots; _i++)
            {
                _vy += SNOW_FALL;
                _x += _v[0];
                _y += _vy;
                if (_i mod 3 != 0) continue;
                draw_set_alpha(1 - _i / (dots * 1.2));
                draw_circle(_x, _y, 3 * text_size, false);
            }
            draw_set_alpha(1);
        }
        draw_sprite_ext(spr_xmas_snowball, 0, _b[0], _b[1], 1.25 * _b[2], 1.25 * _b[2], t * 8, c_white, 1);
        static _cols = [make_colour_rgb(255, 230, 90), make_colour_rgb(255, 160, 40), make_colour_rgb(255, 70, 60)];
        var _lv = strength(_p) * 3, _mx = _p.x, _my = _p.y + 20;
        draw_set_colour(make_colour_rgb(20, 16, 40));
        draw_roundrect(_mx - 39, _my, _mx + 39, _my + 12, false);
        for (var _i = 0; _i < 3; _i++)
        {
            var _k = clamp(_lv - _i, 0, 1);
            if (_k <= 0) break;
            draw_set_colour(_cols[_i]);
            draw_rectangle(_mx - 36 + _i * 24.5, _my + 3, _mx - 36 + _i * 24.5 + 22.5 * _k, _my + 9, false);
        }
        draw_set_colour(c_white);
        draw_roundrect(_mx - 39, _my, _mx + 39, _my + 12, true);
    };

    /// What snake _p says, over its head (and over the snow, if it's snow-blind).
    static draw_note = function(_p)
    {
        if (_p.note_t <= 0 || _p.buried > 0) return;
        var _w = string_length(_p.note) * 9 * text_size, _blind = covered(_p) && _p.blind_t > SNOW_SLIDE;
        // (In the middle of the snow: where the snake is under it stays a secret.)
        hud_text(_blind ? from_side(_p.pid, 296) : clamp(_p.x, _w + 4, SNOW_W - _w - 4), _blind ? 330 : max(190, _p.y - 38 - 20 * text_size - ((_p.serve_t > 0) ? 70 : 0)), _p.note, _blind ? 0.9 * min(1.15, text_size) : 0.6 * text_size, fa_center, _p.note_col, min(1, _p.note_t / 15));
    };

    /// True if snow covers snake _p's side of the screen.
    static covered = function(_p) { return _p.blind_t > 0; };

    /// The snow over snake _p's side of the screen, like that in the snowboard race. The basket behind it stays
    /// free: the other snake has to see it.
    static draw_cover = function(_p)
    {
        static _blobs = [[200, 235, 118], [105, 180, 80], [300, 175, 84], [95, 300, 82], [310, 310, 86], [200, 365, 82], [200, 130, 74], [50, 235, 52], [352, 245, 50], [130, 400, 40], [285, 405, 38], [45, 145, 24], [362, 130, 22], [30, 345, 22], [375, 365, 20], [110, 90, 44], [290, 88, 46], [80, 400, 34], [335, 392, 34]];
        var _q = clamp(_p.blind_t / SNOW_SLIDE, 0, 1), _down = (1 - _q) * 90, _in = _p.cover;
        for (var _l = 0; _l < 3; _l++)
        {
            draw_set_colour([make_colour_rgb(120, 160, 222), make_colour_rgb(222, 236, 253), c_white][_l]);
            draw_set_alpha(_q);
            for (var _i = 0; _i < array_length(_blobs); _i++)
            {
                var _s = _blobs[_i], _r = _s[2] * 0.88 * _in;
                draw_circle(from_side(_p.pid, 122 + _s[0] * 0.87) - ((_l == 2) ? _r * 0.16 : 0), 142 + _s[1] * 0.88 + _down - ((_l == 2) ? _r * 0.18 : 0), max(2, _r * [1.05, 1, 0.72][_l]), false);
            }
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };

    /// The snow that comes down at the end, the heap it makes, and the hat on top of it.
    static draw_end = function()
    {
        for (var _i = 0; _i < array_length(halves); _i++)
        {
            var _h = halves[_i];
            draw_sprite_general(spr_xmas_snowplank, SNOW_FILL - 1, _h.left ? 0 : 46, 0, 46, 20, _h.x, _h.y, 1, 1, _h.ang, c_white, c_white, c_white, c_white, 1);
        }
        for (var _l = 0; _l < 2; _l++)
        {
            draw_set_colour((_l == 0) ? make_colour_rgb(127, 170, 224) : make_colour_rgb(244, 250, 255));
            for (var _i = 0; _i < array_length(chunks); _i++) draw_circle(chunks[_i].x, chunks[_i].y + (1 - _l) * 2, chunks[_i].r + (1 - _l) * 1.5, false);
        }
        draw_set_colour(c_white);
        if (winner < 0) return;
        var _p = snakes[1 - winner], _q = _p.buried;
        if (_q <= 0) return;
        // The hat pops out once it's all down, and wiggles: somebody is in there.
        var _top = SNOW_FLOOR + 4 - 74 * _q, _up = clamp((drop_t - 60) / 6, 0, 1);
        if (_up > 0) draw_sprite_ext((_p.who == VETO) ? spr_xmas_vetohat : spr_xmas_hat, (_p.who == VETO) ? 0 : _p.who, _p.x + 2, _top - 12 * _up + 14 * (1 - _up), _p.facing, 1, (drop_t mod 70 < 24) ? sin(drop_t * 0.9) * 9 : 0, c_white, 1);
        draw_sprite_ext(spr_xmas_heap, 0, _p.x, SNOW_FLOOR + 4, 0.95 + 0.15 * _q, 0.9 * _q, 0, c_white, 1);
    };

    /// Player _p's name, and the snowballs it has in the other one's basket (640 x 360).
    static draw_score = function(_p)
    {
        var _sn = obj_game.xmas.snakes[_p.who], _left = _p.pid == 0, _n = rigs[1 - _p.pid].n;
        hud_text(_left ? 8 : 632, 4, _left ? label(0) + " " + _sn.name : _sn.name + " " + label(1), 0.42, _left ? fa_left : fa_right, _sn.colour);
        for (var _i = 0; _i < SNOW_FILL; _i++)
        {
            var _x = _left ? 14 + _i * 13 : 626 - _i * 13;
            draw_set_colour(make_colour_rgb(150, 170, 226));
            draw_circle(_x, 28, 6, false);
            draw_set_colour(make_colour_rgb(20, 26, 70));
            draw_circle(_x, 28, 5, false);
            draw_set_colour(c_white);
            if (_i < _n) draw_sprite_ext(spr_xmas_snowball, 0, _x, 28, 0.62, 0.62, 0, c_white, 1);
        }
    };

    static draw_over = function()
    {
        if (!draw_results(obj_game.xmas.snakes[snakes[winner].who].name + " WINS!", "REMATCH", tally())) return;
        for (var _i = 0; _i < 2; _i++)
        {
            draw_result(_i, snakes[_i].who, winner == _i, true, string(rigs[1 - _i].n) + " OUT OF " + string(SNOW_FILL));
            // (The loser is still in its heap, up to its hat.)
            if (winner != _i) draw_sprite_ext(spr_xmas_heap, 0, 208 + _i * 220, 213, 0.8, 0.78, 0, c_white, 1);
        }
    };
}
