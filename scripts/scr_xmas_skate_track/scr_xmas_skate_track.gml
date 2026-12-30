/// A gray test of a new skating track for ROCKIN' AROUND THE HISS-MAS TREE (see scr_xmas_skate), to try its shape before
/// there are pictures of it. On the page of the HISS-MAS GAMES: 4 on the skating's card (only on one PC).
///
/// It's no oval: from the start over a hump in the middle, round the right side, up a ramp and along a raised track at the
/// back, with the stand under it, and down again on the left. It's TRACK_WIDE snakes wide, and the snow beyond the red lines
/// is wide here and missing there. The camera is twice as far away as on the other rinks, and higher.
///
/// The rules are those of the other rinks (HissSkate). They only know "how far along the round" and "how far from the
/// middle", with the red lines at SKATE_IN and SKATE_OUT: place() and spot() make that fit the track, however wide it is there.
#macro SKATE_TEST 99            // its number, instead of a level's
#macro TRACK_LEN 2000           // the camera: how much it magnifies...
#macro TRACK_FAR 2262           // ... how far away it is...
#macro TRACK_HIGH 1730          // ... how high...
#macro TRACK_SKY -1242          // ... and where on the screen the horizon would be
#macro TRACK_WIDE 2.5           // so many snakes wide is the ice everywhere, from the outer red line inwards (0: as in the list of the line, from 3 to 5)
#macro TRACK_BOARD 8            // from the end of the snow (as far as a snake gets) to the boards

/// The track's rules (see xmas_skate_levels).
function xmas_skate_track_rules()
{
    return
    {
        name: "GRAY TEST TRACK", size: 1.2, laps: 6, crowd: 0, cocoa: 960, machine: 0, amok: 0, holes: 0, look: 1, carousel: false, puddings: 0, kids: 0, hockey: false,
        tip: "Up the hump, and over the bridge.", stand: [410, 780, 196, 2], tree: undefined, piles: [],
    };
}

/// The middle line of the track, all the way round, in even steps: at: an array of { x, y, w (from red line to red line), snow (how
/// wide that is, on each side), z (how high), ang (the way it goes), bend (how much it turns there, radians for each unit) };
/// n: how many; step: from one to the next; long: a round; up1, up2: the first and last one that is raised.
function xmas_skate_track_line()
{
    static _line = undefined;
    if (_line != undefined) return _line;
    // A smooth line is drawn along these: [x, y, w, snow, z].
    var _by =
    [
        [-206, 266, 150, 20, 0], [-129, 243, 136, 10, 0], [-84, 173, 112, 6, 0], [-72, 65, 104, 6, 0], [-43, -39, 102, 8, 0],      // the start, and up the hump
        [28, -87, 104, 8, 0], [112, -89, 108, 8, 0], [184, -46, 110, 8, 0], [217, 53, 114, 8, 0], [236, 166, 132, 10, 0],          // over it
        [281, 246, 156, 16, 0], [360, 275, 172, 22, 0], [445, 255, 170, 24, 0], [516, 186, 136, 14, 0],                             // the bend at the right
        [537, 93, 106, 4, 0], [535, 4, 102, 0, 0], [567, -80, 106, 0, 14], [564, -165, 118, 0, 42],                                 // the ramp
        [487, -234, 128, 0, 80], [363, -251, 130, 0, 80], [237, -251, 130, 0, 80], [104, -251, 130, 0, 80], [-22, -249, 130, 0, 80],    // the raised part
        [-126, -241, 124, 0, 52], [-212, -214, 124, 4, 18], [-299, -205, 140, 18, 0],                                               // down again
        [-402, -239, 164, 28, 0], [-508, -203, 174, 28, 0], [-556, -95, 150, 22, 0], [-552, 36, 122, 12, 0],                        // the left side
        [-516, 155, 134, 16, 0], [-434, 237, 150, 24, 0], [-316, 266, 154, 22, 0],
    ];
    var _n = array_length(_by), _all = [], _long = 0;
    for (var _i = 0; _i < _n; _i++) for (var _k = 0; _k < 40; _k++)
    {
        var _t = _k / 40, _b = [power(1 - _t, 3) / 6, (3 * power(_t, 3) - 6 * _t * _t + 4) / 6, (-3 * power(_t, 3) + 3 * _t * _t + 3 * _t + 1) / 6, power(_t, 3) / 6], _q = [0, 0, 0, 0, 0];
        for (var _j = 0; _j < 4; _j++) for (var _v = 0; _v < 5; _v++) _q[_v] += _b[_j] * _by[(_i + _j - 1 + _n) mod _n][_v];
        array_push(_all, _q);
    }
    var _m = array_length(_all);
    if (TRACK_WIDE > 0)
    {
        // The outer red line stays where the list has it, and the middle line comes to half of TRACK_WIDE from it.
        var _w = TRACK_WIDE * SKATE_TOUCH, _beside = function(_from, _far)
        {
            var _to = [], _c = array_length(_from);
            for (var _i = 0; _i < _c; _i++)
            {
                var _a = _from[(_i + _c - 1) mod _c], _b = _from[(_i + 1) mod _c], _q = _from[_i], _ang = darctan2(_b[1] - _a[1], _b[0] - _a[0]), _d = _far ?? _q[2] / 2;
                array_push(_to, [_q[0] - dsin(_ang) * _d, _q[1] + dcos(_ang) * _d, _q[2], _q[3], _q[4]]);
            }
            return _to;
        };
        _all = _beside(_beside(_all, undefined), -_w / 2);
        for (var _i = 0; _i < _m; _i++) _all[_i][2] = _w;
    }
    for (var _i = 0; _i < _m; _i++) { var _a = _all[_i], _b = _all[(_i + 1) mod _m]; _long += point_distance(_a[0], _a[1], _b[0], _b[1]); }
    // The same line in even steps.
    var _c = round(_long / 10), _step = _long / _c, _at = [], _done = 0;
    for (var _i = 0; _i < _m; _i++)
    {
        var _a = _all[_i], _b = _all[(_i + 1) mod _m], _d = point_distance(_a[0], _a[1], _b[0], _b[1]);
        while (array_length(_at) < _c && array_length(_at) * _step < _done + _d)
        {
            var _t = (array_length(_at) * _step - _done) / _d;
            array_push(_at, { x: lerp(_a[0], _b[0], _t), y: lerp(_a[1], _b[1], _t), w: lerp(_a[2], _b[2], _t), snow: lerp(_a[3], _b[3], _t), z: lerp(_a[4], _b[4], _t), ang: 0, bend: 0 });
        }
        _done += _d;
    }
    var _up1 = _c, _up2 = 0;
    for (var _i = 0; _i < _c; _i++)
    {
        var _a = _at[(_i + _c - 1) mod _c], _b = _at[(_i + 1) mod _c], _q = _at[_i];
        _q.ang = darctan2(_b.y - _a.y, _b.x - _a.x);
        if (_q.snow < 1) _q.snow = 0;
        if (_q.z < 0.5) _q.z = 0;
        else { _up1 = min(_up1, _i); _up2 = max(_up2, _i); }
    }
    for (var _i = 0; _i < _c; _i++) _at[_i].bend = degtorad(angle_difference(_at[(_i + 1) mod _c].ang, _at[(_i + _c - 1) mod _c].ang)) / (2 * _step);
    _line = { at: _at, n: _c, step: _step, long: _long, up1: _up1, up2: _up2 };
    return _line;
}

/// Starts the test (obj_game), from the card or for another go.
function xmas_skate_track_start()
{
    with (obj_game)
    {
        xmas.skate = new HissTrack(character);
        state = "xskate";
        xmas_games_music(1.1);
    }
}

/// The race on it. _first: player 1's snake.
function HissTrack(_first) : HissSkate(_first, SKATE_TEST, xmas_skate_track_rules()) constructor
{
    line = xmas_skate_track_line();
    lap_long = line.long;
    flat = 1.7;

    static award = function(_who) {};           // (only a test: it doesn't count for the cup)

    // ---------- The track ----------

    /// Where the place (_x, _y, _z) is on the screen, _z over the ice there: [x, y, size].
    static at = function(_x, _y, _z = 0)
    {
        var _s = TRACK_LEN / (TRACK_FAR - _y / size);
        return [480 + _x / size * _s, TRACK_SKY + (TRACK_HIGH - (_z + lift(_x, _y)) / size) * _s, _s / size];
    };

    /// How high the track is at (_x, _y).
    static lift = function(_x, _y)
    {
        if (_y > 60 || _x < -330) return 0;
        var _at = line.at, _best = infinity, _i0 = 0, _d;
        for (var _i = line.up1; _i <= line.up2; _i += 4) { _d = sqr(_at[_i].x - _x) + sqr(_at[_i].y - _y); if (_d < _best) { _best = _d; _i0 = _i; } }
        for (var _i = max(line.up1, _i0 - 3), _to = min(line.up2, _i0 + 3); _i <= _to; _i++) { _d = sqr(_at[_i].x - _x) + sqr(_at[_i].y - _y); if (_d < _best) { _best = _d; _i0 = _i; } }
        var _q = _at[_i0];
        if (_best > sqr(_q.w / 2 + _q.snow + TRACK_BOARD + 2)) return 0;
        var _on = ((_x - _q.x) * dcos(_q.ang) + (_y - _q.y) * dsin(_q.ang)) / line.step, _next = _at[(_i0 + sign(_on) + line.n) mod line.n];
        return lerp(_q.z, _next.z, min(1, abs(_on)));
    };

    /// The middle line, _p along the round.
    static look = function(_p)
    {
        var _f = (((_p mod lap_long) + lap_long) mod lap_long) / line.step, _i = floor(_f) mod line.n, _t = frac(_f), _a = line.at[_i], _b = line.at[(_i + 1) mod line.n];
        return { x: lerp(_a.x, _b.x, _t), y: lerp(_a.y, _b.y, _t), w: lerp(_a.w, _b.w, _t), snow: lerp(_a.snow, _b.snow, _t), z: lerp(_a.z, _b.z, _t),
                 ang: _a.ang + angle_difference(_b.ang, _a.ang) * _t, bend: lerp(_a.bend, _b.bend, _t) };
    };

    /// _side (from the middle line, more than 0: outwards) as the rules know it, at _l of the line; and the other way round.
    static to_rules = function(_side, _l)
    {
        var _out = _side > 0, _half = _l.w / 2, _d = abs(_side) - _half, _ice = (SKATE_OUT - SKATE_IN) / 2;
        var _edge = _out ? (SKATE_WALL_OUT - SKATE_ROOM - SKATE_OUT) : (SKATE_IN - SKATE_WALL_IN - SKATE_ROOM), _r;
        if (_d <= 0.05) _r = min(1, abs(_side) / _half) * _ice;
        else if (_d <= _l.snow) _r = _ice + _d / _l.snow * _edge;
        else _r = _ice + _edge + _d - _l.snow;
        return (SKATE_IN + SKATE_OUT) / 2 + (_out ? _r : -_r);
    };
    static from_rules = function(_r, _l)
    {
        _r -= (SKATE_IN + SKATE_OUT) / 2;
        var _out = _r > 0, _far = abs(_r), _half = _l.w / 2, _ice = (SKATE_OUT - SKATE_IN) / 2;
        var _edge = _out ? (SKATE_WALL_OUT - SKATE_ROOM - SKATE_OUT) : (SKATE_IN - SKATE_WALL_IN - SKATE_ROOM), _d;
        if (_far <= _ice) _d = _far / _ice * _half;
        else if (_far <= _ice + _edge) _d = _half + (_far - _ice) / _edge * _l.snow;
        else _d = _half + _l.snow + _far - _ice - _edge;
        return _out ? _d : -_d;
    };

    static spot = function(_x, _y)
    {
        // The nearest one of the line, and from there to the place exactly beside it.
        var _at = line.at, _best = infinity, _p = 0, _side = 0, _l;
        for (var _i = 0; _i < line.n; _i += 5) { var _d = sqr(_at[_i].x - _x) + sqr(_at[_i].y - _y); if (_d < _best) { _best = _d; _p = _i * line.step; } }
        for (var _k = 0; _k < 6; _k++)
        {
            _l = look(_p);
            var _dx = _x - _l.x, _dy = _y - _l.y, _on = _dx * dcos(_l.ang) + _dy * dsin(_l.ang);
            _side = _dy * dcos(_l.ang) - _dx * dsin(_l.ang);
            if (abs(_on) < 0.02) break;
            _p += clamp(_on / max(0.4, 1 - _side * _l.bend), -20, 20);
        }
        return { p: ((_p mod lap_long) + lap_long) mod lap_long, r: to_rules(_side, _l), ang: _l.ang };
    };

    static place = function(_p, _r)
    {
        var _l = look(_p), _side = from_rules(_r, _l);
        return [_l.x - dsin(_l.ang) * _side, _l.y + dcos(_l.ang) * _side, _l.ang];
    };

    static lake = function(_p) { return look(_p).z <= 0; };
    static apart = function(_a, _b) { return abs(ahead(_a.p, _b.p)) > 300; };

    // ---------- Drawing, all in gray ----------

    /// A shape of _points ([x, y] on the screen), for things that bulge outwards.
    static shape = function(_points, _col)
    {
        draw_set_colour(_col);
        draw_primitive_begin(pr_trianglefan);
        for (var _i = 0; _i < array_length(_points); _i++) draw_vertex(_points[_i][0], _points[_i][1]);
        draw_primitive_end();
        draw_set_colour(c_white);
    };

    /// The ground between two lines beside the middle one (_a and _b: see edge).
    static band = function(_a, _b, _col)
    {
        draw_set_colour(_col);
        draw_primitive_begin(pr_trianglestrip);
        for (var _i = 0; _i <= line.n; _i++)
        {
            var _k = _i mod line.n;
            draw_vertex(_a[_k][0], _a[_k][1]);
            draw_vertex(_b[_k][0], _b[_k][1]);
        }
        draw_primitive_end();
        draw_set_colour(c_white);
    };

    static stroke = function(_a, _wide, _col)
    {
        draw_set_colour(_col);
        for (var _i = 0; _i < line.n; _i++) { var _q = _a[_i], _w = _a[(_i + 1) mod line.n]; draw_line_width(_q[0], _q[1], _w[0], _w[1], _wide * _q[2]); }
        draw_set_colour(c_white);
    };

    /// The start: a line for each lane, the inner lane's farther back, the line between the lanes, and the finish.
    static draw_start = function()
    {
        var _flat = function(_p1, _r1, _p2, _r2, _col)
        {
            var _a = place(_p1, _r1), _b = place(_p2, _r1), _c = place(_p2, _r2), _d = place(_p1, _r2);
            shape([at(_a[0], _a[1]), at(_b[0], _b[1]), at(_c[0], _c[1]), at(_d[0], _d[1])], _col);
        };
        draw_set_alpha(0.85);
        for (var _i = 0; _i < 8; _i++) for (var _k = 0; _k < 3; _k++)
            _flat(_k * 11, lerp(SKATE_IN, SKATE_OUT, _i / 8), _k * 11 + 11, lerp(SKATE_IN, SKATE_OUT, (_i + 1) / 8), ((_i + _k) mod 2 == 0) ? c_white : make_colour_rgb(60, 64, 72));
        for (var _i = 0; _i < 2; _i++) _flat(grid[_i] - 2, (_i == 0) ? SKATE_IN : SKATE_MID, grid[_i] + 2, (_i == 0) ? SKATE_MID : SKATE_OUT, c_white);
        for (var _i = -16; _i < -1; _i++) _flat(_i * 10, SKATE_MID - 1.5, _i * 10 + 10, SKATE_MID + 1.5, c_white);
        draw_set_alpha(1);
    };

    /// A piece of the boards: from _b.i on, on the inner (0) or outer (1) side.
    static draw_boards = function(_b)
    {
        var _w = walls[_b.side], _n = line.n;
        draw_primitive_begin(pr_trianglestrip);
        for (var _k = _b.i; _k <= _b.i + 4; _k++)
        {
            var _q = _w[_k mod _n];
            draw_vertex_colour(_q[0], _q[1] - 10 * _q[2], make_colour_rgb(236, 238, 242), 1);
            draw_vertex_colour(_q[0], _q[1], make_colour_rgb(178, 184, 194), 1);
        }
        draw_primitive_end();
        draw_set_colour(make_colour_rgb(84, 90, 102));
        for (var _k = _b.i; _k < _b.i + 4; _k++) { var _q = _w[_k mod _n], _v = _w[(_k + 1) mod _n]; draw_line_width(_q[0], _q[1] - 18 * _q[2], _v[0], _v[1] - 18 * _v[2], 1.4); }
        var _q = _w[_b.i mod _n];
        draw_line_width(_q[0], _q[1], _q[0], _q[1] - 18 * _q[2], 1.4);
        draw_set_colour(c_white);
    };

    /// What will stand inside the track, as plain shapes.
    static tag = function(_x, _y, _text) { hud_text(_x, _y, _text, 0.4, fa_center, c_white); };
    static draw_snowman = function(_o)
    {
        var _x = _o.sx, _y = _o.sy;
        draw_shadow(_x, _y, 50);
        draw_set_colour(make_colour_rgb(188, 150, 152));
        draw_circle(_x, _y - 32, 38, false);
        draw_circle(_x, _y - 86, 27, false);
        draw_line_width(_x - 34, _y - 52, _x - 62, _y - 72, 5);
        draw_line_width(_x + 34, _y - 52, _x + 62, _y - 72, 5);
        draw_set_colour(c_white);
        tag(_x, _y - 42, "SNOWMAN");
    };
    static draw_merry = function(_o)
    {
        var _x = _o.sx, _y = _o.sy, _col = make_colour_rgb(188, 150, 152);
        draw_shadow(_x, _y, 58);
        draw_set_colour(merge_colour(_col, c_black, 0.25));
        draw_ellipse(_x - 52, _y - 20, _x + 52, _y + 14, false);
        draw_rectangle(_x - 5, _y - 70, _x + 5, _y - 4, false);
        shape([[_x, _y - 112], [_x + 56, _y - 64], [_x, _y - 52], [_x - 56, _y - 64]], _col);
        tag(_x, _y - 84, "CAROUSEL");
    };
    static draw_podium = function(_o)
    {
        var _x = _o.sx, _y = _o.sy;
        draw_set_colour(make_colour_rgb(196, 190, 146));
        draw_rectangle(_x - 48, _y - 24, _x - 16, _y, false);
        draw_rectangle(_x - 16, _y - 38, _x + 16, _y, false);
        draw_rectangle(_x + 16, _y - 18, _x + 48, _y, false);
        draw_set_colour(c_white);
        tag(_x, _y - 18, "PODIUM");
    };
    static draw_vip = function(_o)
    {
        var _x = _o.sx, _y = _o.sy;
        for (var _i = 1; _i >= 0; _i--)
        {
            draw_set_colour(merge_colour(make_colour_rgb(142, 178, 146), c_black, _i * 0.15));
            draw_rectangle(_x - 66 + _i * 5, _y - 26 - _i * 24, _x + 66 - _i * 5, _y - _i * 24, false);
        }
        draw_set_colour(c_white);
        tag(_x, _y - 22, "VIP");
    };

    /// The closed way straight across, under the hump.
    static draw_short = function()
    {
        draw_set_colour(make_colour_rgb(120, 126, 136));
        draw_primitive_begin(pr_trianglestrip);
        for (var _i = 0; _i <= 12; _i++)
        {
            var _x = lerp(-24, 178, _i / 12), _y = 196 - dsin(15 * _i) * 22, _a = at(_x, _y - 27), _b = at(_x, _y + 27);
            draw_vertex(_a[0], _a[1]);
            draw_vertex(_b[0], _b[1]);
        }
        draw_primitive_end();
        draw_set_colour(c_white);
        var _c = at(77, 178);
        tag(_c[0], _c[1] - 8, "CLOSED");
    };

    /// The sky, the town, the ground, and what is under the raised part.
    static draw_far = function()
    {
        draw_set_colour(make_colour_rgb(70, 74, 88));
        draw_rectangle(0, 0, SKATE_W, 110, false);
        for (var _i = 0; _i < 24; _i++)
        {
            var _h = 30 + (_i * 37) mod 22, _x = _i * 40;
            draw_set_colour(((_i mod 2) == 0) ? make_colour_rgb(104, 108, 122) : make_colour_rgb(118, 122, 136));
            draw_rectangle(_x, 106 - _h, _x + 38, 112, false);
            draw_triangle(_x, 106 - _h, _x + 38, 106 - _h, _x + 19, 90 - _h, false);
        }
        draw_set_colour(make_colour_rgb(206, 210, 220));
        draw_rectangle(0, 108, SKATE_W, SKATE_H, false);
        // The stand, and the penguins.
        for (var _i = 1; _i >= 0; _i--)
        {
            draw_set_colour(merge_colour(make_colour_rgb(128, 122, 142), c_black, _i * 0.18));
            draw_rectangle(rules.stand[0] - 6 + _i * 4, 174 - _i * 20, rules.stand[1] + 6 - _i * 4, 197 - _i * 20, false);
        }
        draw_set_colour(c_white);
        for (var _i = 0; _i < array_length(seats); _i++) draw_fan(seats[_i], false);
        // The raised part stands on posts, and is that thick.
        draw_set_colour(make_colour_rgb(92, 98, 110));
        for (var _i = line.up1 + 4; _i <= line.up2; _i += 13)
        {
            var _q = walls[0][_i], _g = feet[_i];
            if (_g[1] - _q[1] > 12) draw_line_width(_q[0], _q[1], _q[0], _g[1], 4);
        }
        draw_primitive_begin(pr_trianglestrip);
        for (var _i = line.up1; _i <= line.up2; _i++) { var _q = walls[0][_i], _g = feet[_i]; draw_vertex(_q[0], _q[1] - 1); draw_vertex(_q[0], min(_g[1], _q[1] + 8)); }
        draw_primitive_end();
        draw_set_colour(c_white);
    };

    static draw = function()
    {
        var _m = matrix_get(matrix_world), _s = 640 / SKATE_W;
        var _ox = (shake > 0 && !paused) ? random_range(-1, 1) * shake * 0.12 : 0, _oy = (shake > 0 && !paused) ? random_range(-1, 1) * shake * 0.12 : 0;
        draw_clear(make_colour_rgb(70, 74, 88));
        matrix_set(matrix_world, matrix_multiply(matrix_build(_ox, _oy, 0, 0, 0, 0, _s, _s, 1), _m));
        draw_far();
        draw_short();
        band(walls[0], walls[1], make_colour_rgb(240, 242, 247));
        band(reds[0], reds[1], make_colour_rgb(140, 148, 158));
        draw_set_colour(make_colour_rgb(255, 226, 60));
        for (var _i = 0; _i < array_length(widths); _i++) { var _w = widths[_i]; draw_line_width(_w[0], _w[1], _w[2], _w[3], 1.3); }
        draw_set_colour(c_white);
        stroke(reds[0], 3, make_colour_rgb(196, 60, 70));
        stroke(reds[1], 3, make_colour_rgb(196, 60, 70));
        draw_ice();

        // What moves, among what stands there (already in order), from far to near.
        var _all = [];
        for (var _i = 0; _i < 2; _i++) array_push(_all, { y: snakes[_i].y, f: draw_skater, a: snakes[_i] });
        for (var _i = 0; _i < array_length(mugs); _i++) if (mugs[_i].fly <= 0) array_push(_all, { y: mugs[_i].y, f: draw_mug, a: mugs[_i] });
        array_sort(_all, function(_a, _b) { return sign(_a.y - _b.y); });
        var _k = 0, _n = array_length(_all), _f;
        for (var _i = 0; _i < array_length(things); _i++)
        {
            while (_k < _n && _all[_k].y < things[_i].y) { _f = _all[_k].f; _f(_all[_k].a); _k++; }
            _f = things[_i].f;
            _f(things[_i]);
        }
        while (_k < _n) { _f = _all[_k].f; _f(_all[_k].a); _k++; }
        for (var _i = 0; _i < 2; _i++) draw_tongue(snakes[_i]);
        for (var _i = 0; _i < array_length(mugs); _i++) if (mugs[_i].fly > 0) draw_flying(mugs[_i]);
        for (var _i = 0; _i < array_length(bits); _i++)
        {
            var _b = bits[_i];
            draw_set_colour(_b.col);
            draw_set_alpha(_b.life / _b.full);
            draw_circle(_b.x, _b.y, _b.size, false);
        }
        draw_set_colour(c_white);
        draw_set_alpha(1);
        for (var _i = 0; _i < 2; _i++) draw_note(snakes[_i]);
        matrix_set(matrix_world, _m);
        if (phase == "over") { draw_over(); return; }
        for (var _i = 0; _i < 2; _i++) draw_score(snakes[_i]);
        if (paused) { draw_paused(); return; }
        if (phase == "ready")
        {
            draw_ready();
            body_text(320, 214, rules.name + ": " + string(rules.laps) + " laps", make_colour_rgb(255, 230, 120), fa_center);
        }
        else if (winner >= 0 && end_t > 30) xmas_rainbow_text(320, 96, (winner == 2) ? "A DEAD HEAT!" : obj_game.xmas.snakes[snakes[winner].who].name + " WINS!", 1.1);
    };

    // The lines beside the middle one, on the screen: the red lines and the feet of the boards, inner and outer; and where the
    // inner boards would stand on the ground.
    static edge = function(_i, _side, _z)
    {
        // (In a tight bend the inner side doesn't go past the middle of the bend: there the line would turn back on itself.)
        var _q = line.at[_i];
        if (_side * _q.bend > 0.9) _side = 0.9 / _q.bend;
        var _x = _q.x - dsin(_q.ang) * _side, _y = _q.y + dcos(_q.ang) * _side, _s = TRACK_LEN / (TRACK_FAR - _y / size);
        return [480 + _x / size * _s, TRACK_SKY + (TRACK_HIGH - _z / size) * _s, _s / size, _y];
    };
    reds = [[], []];
    walls = [[], []];
    feet = [];
    for (var _i = 0; _i < line.n; _i++)
    {
        var _q = line.at[_i], _far = _q.w / 2 + _q.snow + TRACK_BOARD;
        for (var _k = 0; _k < 2; _k++)
        {
            array_push(reds[_k], edge(_i, (_k * 2 - 1) * _q.w / 2, _q.z));
            array_push(walls[_k], edge(_i, (_k * 2 - 1) * _far, _q.z));
        }
        array_push(feet, edge(_i, -_far, 0));
    }
    // How wide the ice is: a thin yellow line for each snake (as wide as two of them are apart when they touch), from the
    // outer red line inwards, as far as the inner one. Pieces of them, on the screen: [x1, y1, x2, y2].
    widths = [];
    for (var _i = 0; _i < line.n; _i++)
    {
        var _j = (_i + 1) mod line.n, _w1 = line.at[_i].w, _w2 = line.at[_j].w;
        for (var _d = SKATE_TOUCH; _d < max(_w1, _w2); _d += SKATE_TOUCH)
        {
            var _a = edge(_i, _w1 / 2 - _d, line.at[_i].z), _b = edge(_j, _w2 / 2 - _d, line.at[_j].z), _t1 = 0, _t2 = 1;
            // (One that comes to the inner red line in this piece ends there.)
            if (_d > _w1) _t1 = (_d - _w1) / (_w2 - _w1);
            else if (_d > _w2) _t2 = (_d - _w1) / (_w2 - _w1);
            array_push(widths, [lerp(_a[0], _b[0], _t1), lerp(_a[1], _b[1], _t1), lerp(_a[0], _b[0], _t2), lerp(_a[1], _b[1], _t2)]);
        }
    }
    // What stands there, from far to near.
    things = [];
    for (var _k = 0; _k < 2; _k++) for (var _i = 0; _i < line.n; _i += 4) array_push(things, { y: walls[_k][min(_i + 2, line.n - 1)][3], f: draw_boards, i: _i, side: _k });
    var _put = function(_x, _y, _f) { var _a = at(_x, _y); array_push(things, { y: _y, f: _f, sx: _a[0], sy: _a[1] }); };
    _put(-330, 90, draw_snowman);
    _put(395, 70, draw_merry);
    _put(77, 118, draw_podium);
    _put(77, 296, draw_vip);
    array_sort(things, function(_a, _b) { return sign(_a.y - _b.y); });
    // The penguins under the raised part.
    seats = [];
    for (var _row = 1; _row >= 0; _row--) for (var _x = rules.stand[0] + 12 + _row * 14; _x < rules.stand[1] - 6; _x += 29)
        array_push(seats, { x: _x, y: 188 - _row * 20, s: 0.6, who: irandom(1), kid: false, odd: irandom(359), gear: "" });

    // The start: the inner lane's line is farther back.
    grid = [-110, -50];
    for (var _i = 0; _i < 2; _i++)
    {
        var _p = snakes[_i], _lane = (_i == inside) ? 0 : 1, _r = lerp(SKATE_IN, SKATE_OUT, 0.25 + 0.5 * _lane), _far = grid[_lane] - 24, _to = place(_far, _r);
        _p.x = _to[0];
        _p.y = _to[1];
        _p.h = _to[2];
        _p.old_x = _p.x;
        _p.old_y = _p.y;
        _p.p = lap_long + _far;
        _p.dist = _far;
        for (var _k = 0; _k < 5; _k++) { var _g = place(_far - 13 * (_k + 1), _r); _p.segs[_k] = [_g[0], _g[1], 0]; }
    }
    rules.holes = 3;
    repeat (rules.holes) new_ice();
}
