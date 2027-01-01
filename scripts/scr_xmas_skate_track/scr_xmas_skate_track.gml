/// THE SNOWMAN SPEEDWAY, the third level of ROCKIN' AROUND THE HISS-MAS TREE (see scr_xmas_skate): a race on a longer and harder track.
///
/// It's no oval: from the start over a hump in the middle, round the right side, up a ramp and along a raised track at the
/// back, with the stand under it, and down again on the left. It's TRACK_WIDE snakes wide, and the snow beyond the red lines
/// is wide here and missing there. The camera is twice as far away as on the other rinks, and higher.
///     The split: after the bridge there's an island of snow in the middle, with a pile on it (a snake that hits that is stuck in it,
///         headfirst). The way round the outside is wider (TRACK_UPPER), the one on the inside shorter and narrower (TRACK_LOWER).
///     The closed way: under the hump, between the podium and the VIPs, from one side to the other: much shorter, but only SHORT_WIDE wide,
///         with a little snow beyond its red lines, and then deep snow, where a snake is stuck for long. A bar, striped yellow and black,
///         is in the way at each end: a snake has to jump over both. One that doesn't falls, and gets back on the track in front of
///         the way's beginning, from both of them: so whoever fails at the second bar has been in there for nothing. Only a snake that
///         steers right there gets into it; any other one stays on the track, however the ice carries it.
///     The snowman: until the snake in front begins round GIANT_LAP the children throw snowballs from the left bend to the finish, as on
///         rink 2, and build a huge snowman. Then they stop, and he comes alive: whoever skates by there gets his fist (but only a snake
///         that has begun round GIANT_LAP itself: until then nothing of him touches the one behind). It rises over a
///         snake and follows it, stops where the snake will be (the ring on the ice), and comes down. A snake under it lies under the
///         snow for twice as long as a hole takes, or one and a half times with GIANT_TAPS taps of Jump, and the children cheer.
///
/// The rules are those of the other rinks (HissSkate). They only know "how far along the round" and "how far from the
/// middle", with the red lines at SKATE_IN and SKATE_OUT: place() and spot() make that fit the track, however wide it is there.
#macro TRACK_LEN 2000           // the camera: how much it magnifies...
#macro TRACK_FAR 2262           // ... how far away it is...
#macro TRACK_HIGH 1730          // ... how high...
#macro TRACK_SKY -1242          // ... and where on the screen the horizon would be
#macro TRACK_WIDE 2.5           // so many snakes wide is the ice, from the outer red line inwards...
#macro TRACK_UPPER 2            // ... but after the bridge, where it splits, the way round the outside is this...
#macro TRACK_LOWER 1.5          // ... and the one on the inside this...
#macro TRACK_ISLE 38            // ... with an island of snow between them, at the most so wide...
#macro TRACK_HEAP 15            // ... and a pile on that, from its middle
#macro TRACK_BOARD 8            // from the end of the snow (as far as a snake gets) to the boards
#macro SHORT_WIDE 1.5           // the closed way: so many snakes wide...
#macro SHORT_SNOW 4             // ... with so much snow on each side, and then it's deep
#macro SHORT_BAR 13             // a bar is so high, a snake has to be higher...
#macro SHORT_FROM 36            // ... and so far it is from where the way leaves the track, and comes back to it
#macro SHORT_WANT 20           // steps a snake that steered right may still go into it
#macro SHORT_ROUGH 0.82         // the ice there isn't smooth: a snake is slower by this
#macro SHORT_DOWN 152           // steps a snake lies there after a bar...
#macro SHORT_DEEP 205           // ... or is stuck in the deep snow...
#macro SHORT_TAP 3              // ... less so many for each tap of Jump
#macro GIANT_X -330             // where the snowman stands...
#macro GIANT_Y 157
#macro GIANT_LAP 4              // ... and the round of the snake in front in which he comes alive...
#macro GIANT_WAKE 100           // ... which takes so many steps
#macro GIANT_LIFT 26            // steps his fist rises and follows a snake...
#macro GIANT_DROP 54            // ... and steps from when it stops until it hits the ice, there where the ring is...
#macro GIANT_FALL 9             // ... of which it falls only in the last ones
#macro GIANT_FIST 34            // so far from its middle it gets a snake
#macro GIANT_MOOD 25            // with a snake in reach he strikes after so many steps, on average
#macro GIANT_UNDER 201          // steps a snake is under the snow...
#macro GIANT_TAP 11             // ... less so many for each tap of Jump...
#macro GIANT_TAPS 5             // ... but only for the first ones
#macro SHORT_P 100000           // places on it are "along the round" from here on (see HissTrack.spot)

/// The rules of level _level, which has this track (see xmas_skate_levels), for HissTrack. (The thin ice only comes when the track is there.)
function xmas_skate_track_rules(_level)
{
    var _rules = variable_clone(xmas_skate_levels()[_level]);
    _rules.holes = 0;
    return _rules;
}

/// Penguins in a stand, sitting close, in families, with a part of the seats empty here and there: from _x1 to _x2 in the first row, whose
/// floor is at _y, _rows rows, each _in shorter at both ends and _up higher, a seat each _gap, _s their size; _fill: how full it is (0 to 1).
/// As xmas_skate_crowd has them, and row.
function xmas_skate_seats(_x1, _x2, _y, _rows, _in, _up, _gap, _s, _fill)
{
    var _all = [];
    for (var _row = _rows - 1; _row >= 0; _row--)
    {
        var _n = floor((_x2 - _x1 - _row * _in * 2) / _gap) + 1, _from = (_x1 + _x2 - (_n - 1) * _gap) / 2, _left = 0, _who = 0, _kin = 0;
        // (Which seats are empty: as many in each row, and hardly ever two side by side.)
        var _empty = array_create(_n, false), _free = round(_n * (1 - _fill)), _tries = 0;
        while (_free > 0)
        {
            var _i = irandom(_n - 1);
            if (_empty[_i] || (++_tries < 60 && ((_i > 0 && _empty[_i - 1]) || (_i < _n - 1 && _empty[_i + 1])))) continue;
            _empty[_i] = true;
            _free--;
        }
        for (var _i = 0; _i < _n; _i++)
        {
            // (A family: a grown-up, small ones, and mostly another grown-up.)
            if (_left <= 0) { _kin = irandom_range(2, 4); _left = _kin; _who = irandom(1); }
            var _kid = _left < _kin && (_left > 1 || irandom(2) == 0);
            _left--;
            if (_empty[_i]) continue;
            array_push(_all, { x: _from + _i * _gap + random_range(-1.5, 1.5), y: _y - _row * _up, s: (_kid ? random_range(0.74, 0.88) : 1) * _s, who: _who, kid: _kid, odd: irandom(359), gear: "", row: _row });
        }
    }
    return _all;
}

/// The middle line of the track, all the way round, in even steps: at: an array of { x, y, w (from red line to red line), snow (how
/// wide that is, on each side), z (how high), up, gap, low (of w: the way round the outside, the island and the way on the inside, where
/// it splits; elsewhere gap is 0), ang (the way it goes), bend (how much it turns there, radians for each unit) };
/// n: how many; step: from one to the next; long: a round; up1, up2: the first and last one that is raised; split1, split2: ... that is
/// wider for the split.
function xmas_skate_track_line()
{
    static _line = undefined;
    if (_line != undefined) return _line;
    // A smooth line is drawn along these: [x, y, w, snow, z]. (Its outer edge, w / 2 from it, is the outer red line.)
    var _by =
    [
        [-258, 281, 80, 10, 0], [-193, 262, 80, 8, 0], [-144, 205, 80, 6, 0], [-120, 123, 80, 6, 0], [-127, 51, 80, 6, 0], [-110, -29, 80, 6, 0], [-40, -69, 80, 6, 0],   // the start, round the snowman, and up the hump
        [40, -80, 92, 8, 0], [112, -89, 108, 8, 0], [184, -46, 110, 8, 0], [217, 53, 114, 8, 0], [236, 166, 132, 10, 0],            // over it
        [281, 246, 156, 16, 0], [360, 275, 172, 22, 0], [445, 255, 170, 24, 0], [522, 190, 120, 14, 0],                             // the bend at the right
        [533, 107, 80, 4, 0], [490, 25, 80, 2, 0], [513, -62, 80, 0, 10], [566, -152, 100, 0, 40],                                  // round the carousel, and the ramp
        [487, -234, 128, 0, 80], [363, -251, 130, 0, 80], [237, -251, 130, 0, 80], [104, -251, 130, 0, 80], [-22, -249, 130, 0, 80],    // the raised part
        [-126, -241, 124, 0, 52], [-212, -214, 124, 4, 18], [-299, -205, 140, 12, 0],                                               // down again
        [-402, -239, 164, 14, 0], [-508, -203, 174, 16, 0], [-556, -95, 150, 18, 0], [-552, 36, 122, 12, 0],                        // the split, and the left side
        [-516, 155, 134, 16, 0], [-434, 237, 150, 24, 0], [-345, 268, 140, 18, 0],
    ];
    var _n = array_length(_by), _all = [], _long = 0;
    for (var _i = 0; _i < _n; _i++) for (var _k = 0; _k < 40; _k++)
    {
        var _t = _k / 40, _b = [power(1 - _t, 3) / 6, (3 * power(_t, 3) - 6 * _t * _t + 4) / 6, (-3 * power(_t, 3) + 3 * _t * _t + 3 * _t + 1) / 6, power(_t, 3) / 6], _q = [0, 0, 0, 0, 0];
        for (var _j = 0; _j < 4; _j++) for (var _v = 0; _v < 5; _v++) _q[_v] += _b[_j] * _by[(_i + _j - 1 + _n) mod _n][_v];
        array_push(_all, _q);
    }
    var _m = array_length(_all);
    // The outer red line stays where the list has it, and the middle line comes to half of the width from it. After the bridge (the
    // numbers: where in the list) the ice gets wider, for both ways, and the island between them; before and after that the two
    // are only parts of the one way. [..., the outer way, the island, the inner way]
    var _beside = function(_from, _far)
    {
        var _to = [], _c = array_length(_from);
        for (var _i = 0; _i < _c; _i++)
        {
            var _a = _from[(_i + _c - 1) mod _c], _b = _from[(_i + 1) mod _c], _q = _from[_i], _ang = darctan2(_b[1] - _a[1], _b[0] - _a[0]), _d = (_far == undefined) ? _q[2] / 2 : -_far[_i][2] / 2;
            array_push(_to, [_q[0] - dsin(_ang) * _d, _q[1] + dcos(_ang) * _d, _q[2], _q[3], _q[4]]);
        }
        return _to;
    };
    var _soft = function(_from, _to, _x) { var _t = clamp((_x - _from) / (_to - _from), 0, 1); return _t * _t * (3 - 2 * _t); };
    var _part = TRACK_UPPER / (TRACK_UPPER + TRACK_LOWER), _wide = [];
    for (var _i = 0; _i < _m; _i++)
    {
        var _u = _i / 40, _more = _soft(26.4, 27.8, _u) * (1 - _soft(29, 31.2, _u)), _gap = TRACK_ISLE * _soft(27.1, 28.7, _u) * (1 - _soft(28.8, 30, _u));
        var _up = lerp(TRACK_WIDE * _part, TRACK_UPPER, _more) * SKATE_TOUCH, _low = lerp(TRACK_WIDE * (1 - _part), TRACK_LOWER, _more) * SKATE_TOUCH;
        array_push(_wide, [_up, _low, _up + _gap + _low, _gap]);
    }
    _all = _beside(_beside(_all, undefined), _wide);
    for (var _i = 0; _i < _m; _i++) { var _w = _wide[_i]; _all[_i][2] = _w[2]; array_push(_all[_i], _w[0], _w[3], _w[1]); }
    for (var _i = 0; _i < _m; _i++) { var _a = _all[_i], _b = _all[(_i + 1) mod _m]; _long += point_distance(_a[0], _a[1], _b[0], _b[1]); }
    // The same line in even steps.
    var _c = round(_long / 10), _step = _long / _c, _at = [], _done = 0;
    for (var _i = 0; _i < _m; _i++)
    {
        var _a = _all[_i], _b = _all[(_i + 1) mod _m], _d = point_distance(_a[0], _a[1], _b[0], _b[1]);
        while (array_length(_at) < _c && array_length(_at) * _step < _done + _d)
        {
            var _t = (array_length(_at) * _step - _done) / _d;
            array_push(_at, { x: lerp(_a[0], _b[0], _t), y: lerp(_a[1], _b[1], _t), w: lerp(_a[2], _b[2], _t), snow: lerp(_a[3], _b[3], _t), z: lerp(_a[4], _b[4], _t), up: lerp(_a[5], _b[5], _t), gap: lerp(_a[6], _b[6], _t), low: lerp(_a[7], _b[7], _t), ang: 0, bend: 0 });
        }
        _done += _d;
    }
    var _up1 = _c, _up2 = 0, _split1 = _c, _split2 = 0;
    for (var _i = 0; _i < _c; _i++)
    {
        var _a = _at[(_i + _c - 1) mod _c], _b = _at[(_i + 1) mod _c], _q = _at[_i];
        _q.ang = darctan2(_b.y - _a.y, _b.x - _a.x);
        if (_q.snow < 1) _q.snow = 0;
        if (_q.w > TRACK_WIDE * SKATE_TOUCH + 0.1) { _split1 = min(_split1, _i); _split2 = max(_split2, _i); }
        if (_q.z < 0.5) _q.z = 0;
        else { _up1 = min(_up1, _i); _up2 = max(_up2, _i); }
    }
    for (var _i = 0; _i < _c; _i++) _at[_i].bend = degtorad(angle_difference(_at[(_i + 1) mod _c].ang, _at[(_i + _c - 1) mod _c].ang)) / (2 * _step);
    _line = { at: _at, n: _c, step: _step, long: _long, up1: _up1, up2: _up2, split1: _split1, split2: _split2 };
    return _line;
}

/// The closed way: its middle line, in even steps ({ x, y, ang }), from the ice on the left of the hump to that on its right.
function xmas_skate_track_short()
{
    static _line = undefined;
    if (_line != undefined) return _line;
    var _by = [[-284, 308], [-225, 284], [-166, 260], [-104, 244], [-41, 233], [23, 230], [86, 233], [149, 243], [211, 259], [270, 283], [329, 308]], _all = [], _at = [], _done = 0;
    for (var _i = 0; _i < array_length(_by) - 3; _i++) for (var _k = 0; _k < 20; _k++)
    {
        var _t = _k / 20, _b = [power(1 - _t, 3) / 6, (3 * power(_t, 3) - 6 * _t * _t + 4) / 6, (-3 * power(_t, 3) + 3 * _t * _t + 3 * _t + 1) / 6, power(_t, 3) / 6], _q = [0, 0];
        for (var _j = 0; _j < 4; _j++) for (var _v = 0; _v < 2; _v++) _q[_v] += _b[_j] * _by[_i + _j][_v];
        array_push(_all, _q);
    }
    for (var _i = 0; _i < array_length(_all) - 1; _i++)
    {
        var _a = _all[_i], _b = _all[_i + 1], _d = point_distance(_a[0], _a[1], _b[0], _b[1]), _ang = darctan2(_b[1] - _a[1], _b[0] - _a[0]);
        while (array_length(_at) * 5 < _done + _d)
        {
            var _t = (array_length(_at) * 5 - _done) / _d;
            array_push(_at, { x: lerp(_a[0], _b[0], _t), y: lerp(_a[1], _b[1], _t), ang: _ang });
        }
        _done += _d;
    }
    _line = _at;
    return _line;
}

/// The race on it. _first: player 1's snake; _level: which level it is.
function HissTrack(_first, _level) : HissSkate(_first, _level, xmas_skate_track_rules(_level)) constructor
{
    line = xmas_skate_track_line();
    // The closed way: its line, the first and last piece of that beyond the red line of the track, how long it is between them, from
    // where to where on the round it leads, its width as look() has it, where on it its bars are, steps each of them still shakes, and steps each snake may still go in.
    short = { at: xmas_skate_track_short(), i1: 0, i2: 0, long: 0, from: 0, to: 0, l: { w: SHORT_WIDE * SKATE_TOUCH, snow: SHORT_SNOW }, bars: [0, 0], hit: [0, 0], rough: SHORT_ROUGH, want: [0, 0] };
    heaps = [];                 // piles of snow on the ice: { x, y, r }
    // The snowman: wake (0 to 1: how far he has come alive), what his fist does (wait | lift | drop | back) and for how many steps, steps
    // until he may strike again, whom he is after, where the fist comes down, with which arm (-1: the left one on the screen), steps the
    // children still cheer, how often each snake has tapped Jump under the snow, and from where to where on the round he reaches.
    giant = { neck: [0, 0, 0], awake: false, wake: 0, state: "wait", t: 0, cd: 0, who: 0, x: 0, y: 0, arm: -1, glee: 0, taps: [0, 0], from: (line.split2 + 2) * line.step, to: line.long - 20 };
    posts = [];                 // where the children stand: see kid_at
    lap_long = line.long;
    flat = 1.7;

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
        return { x: lerp(_a.x, _b.x, _t), y: lerp(_a.y, _b.y, _t), w: lerp(_a.w, _b.w, _t), up: lerp(_a.up, _b.up, _t), gap: lerp(_a.gap, _b.gap, _t), low: lerp(_a.low, _b.low, _t), snow: lerp(_a.snow, _b.snow, _t), z: lerp(_a.z, _b.z, _t),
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

    /// The place of the track beside (_x, _y): { p: along the round, side: how far from the middle line (more than 0: outwards), l: see look }.
    static beside = function(_x, _y)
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
        return { p: ((_p mod lap_long) + lap_long) mod lap_long, side: _side, l: _l };
    };

    /// The same for the closed way: { q: how far along it, side, ang }.
    static beside_short = function(_x, _y)
    {
        var _at = short.at, _best = infinity, _i0 = 0;
        for (var _i = 0; _i < array_length(_at); _i++) { var _d = sqr(_at[_i].x - _x) + sqr(_at[_i].y - _y); if (_d < _best) { _best = _d; _i0 = _i; } }
        var _q = _at[_i0], _dx = _x - _q.x, _dy = _y - _q.y;
        return { q: (_i0 - short.i1) * 5 + clamp(_dx * dcos(_q.ang) + _dy * dsin(_q.ang), -2.5, 2.5), side: _dy * dcos(_q.ang) - _dx * dsin(_q.ang), ang: _q.ang };
    };

    /// Where the track splits its red lines aren't beside the middle line: how much the way goes to the outside there, in degrees, _side
    /// from the middle at _p of the round (_l: see look).
    static flow = function(_p, _side, _l)
    {
        if (_p < (line.split1 - 1) * line.step || _p > (line.split2 + 1) * line.step) return 0;
        var _s = [0, 0], _half = _l.w / 2, _upper = _side > _l.low - _half + _l.gap / 2;
        var _t = clamp(_upper ? (_half - _side) / _l.up : (_side + _half) / _l.low, 0, 1);
        for (var _i = 0; _i < 2; _i++) { var _o = look(_p + _i * 12 - 6); _s[_i] = _upper ? _o.w / 2 - _t * _o.up : _t * _o.low - _o.w / 2; }
        return darctan2(_s[1] - _s[0], 12 * max(0.4, 1 - _side * _l.bend));
    };

    /// On the closed way p is SHORT_P and how far along it; ahead() knows where on the round that is. More than on the other rinks:
    /// short: true on the closed way; out: how far beyond the outer red line of the track; isle: true on the island of the split.
    static spot = function(_x, _y)
    {
        var _m = beside(_x, _y), _l = _m.l, _half = _l.w / 2, _out = _m.side - _half;
        if (_out > 0 && short.long > 0)
        {
            // (Beside its mouths there's the track's own snow, and its boards; behind those the deep snow is a part of it.)
            var _s = beside_short(_x, _y), _d = abs(_s.side), _wide = short.l.w / 2;
            // (It only leads a snake along between its bars: before and after them that one goes the way of the track.)
            if (_s.q > -60 && _s.q < short.long + 60 && (_d <= _wide || (_out > _l.snow + TRACK_BOARD && _d < _wide + short.l.snow + 40)))
                return { p: SHORT_P + clamp(_s.q, 0, short.long), r: to_rules(_s.side, short.l), ang: (_s.q > short.bars[0] - 4 && _s.q < short.bars[1] + 4) ? _s.ang : _l.ang, short: true, side: _s.side, out: _out - _l.snow, isle: false };
        }
        return { p: _m.p, r: to_rules(_m.side, _l), ang: _l.ang + flow(_m.p, _m.side, _l), short: false, side: _m.side, out: _out - _l.snow, isle: _m.side < _half - _l.up && _m.side > _l.low - _half };
    };

    static place = function(_p, _r)
    {
        if (_p > SHORT_P / 2)
        {
            // (Before it and after it: the track.)
            var _q = _p - SHORT_P;
            if (_q < 0) _p = short.from + _q;
            else if (_q > short.long) _p = short.to + _q - short.long;
            else
            {
                var _f = _q / 5, _i = min(short.i1 + floor(_f), array_length(short.at) - 2), _a = short.at[_i], _b = short.at[_i + 1], _off = from_rules(_r, short.l);
                return [lerp(_a.x, _b.x, frac(_f)) - dsin(_a.ang) * _off, lerp(_a.y, _b.y, frac(_f)) + dcos(_a.ang) * _off, _a.ang];
            }
        }
        var _l = look(_p), _side = from_rules(_r, _l);
        return [_l.x - dsin(_l.ang) * _side, _l.y + dcos(_l.ang) * _side, _l.ang + flow(((_p mod lap_long) + lap_long) mod lap_long, _side, _l)];
    };

    /// Where on the round _p is, also on the closed way: that leads evenly from its one end to the other.
    static along = function(_p) { return (_p > SHORT_P / 2) ? lerp(short.from, short.to, clamp((_p - SHORT_P) / short.long, 0, 1)) : _p; };
    static ahead = function(_from, _to)
    {
        var _d = along(_to) - along(_from);
        if (_d > lap_long / 2) _d -= lap_long;
        if (_d < -lap_long / 2) _d += lap_long;
        return _d;
    };

    /// (No thin ice where it's raised, where it splits, and where the closed way begins and ends; and no cocoa where it splits.)
    static busy = function(_p) { return _p > SHORT_P / 2 || (_p > line.split1 * line.step && _p < line.split2 * line.step); };
    static lake = function(_p) { return !busy(_p) && look(_p).z <= 0 && (_p < short.from - 110 || _p > short.from + 70) && (_p < short.to - 70 || _p > short.to + 170); };
    static snowy = function(_sp) { return _sp.isle || dusty(_sp.r); };

    /// Back on the ice, but not on the island: beside it.
    static onto = function(_p, _r)
    {
        if (_p > SHORT_P / 2 && _p < SHORT_P + short.long) return place(_p, _r);
        var _to = place(_p, _r), _m = beside(_to[0], _to[1]), _l = _m.l, _half = _l.w / 2;
        if (_l.gap < 1 || _m.side > _half - _l.up + 14 || _m.side < _l.low - _half - 14) return _to;
        return place(_m.p, to_rules((_m.side > _l.low - _half + _l.gap / 2) ? _half - _l.up / 2 : _l.low / 2 - _half, _l));
    };

    /// From the bars of the closed way, and from the snow before the first one: to the middle of the track, where that way begins. From
    /// the deep snow in there: to its middle, with room for a run at the second bar.
    static home = function(_p)
    {
        if (_p.how == "bar") return place(short.from, SKATE_MID);
        // (From under the snow: to the inner side.)
        if (_p.how == "under") return onto(_p.p + 40, SKATE_IN + 36);
        if (_p.p < SHORT_P / 2) return onto(_p.p + ((_p.how == "water") ? 66 : 40), (_p.how == "water") ? SKATE_MID : clamp(spot(_p.x, _p.y).r, SKATE_IN + 36, SKATE_OUT - 36));
        var _q = _p.p - SHORT_P;
        return (_q < short.bars[0]) ? place(short.from, SKATE_MID) : place(SHORT_P + clamp(_q + 8, short.bars[0] + 14, short.bars[1] - 90), SKATE_MID);
    };
    static tapped = function(_p)
    {
        if (_p.how == "under") return (++giant.taps[_p.pid] <= GIANT_TAPS) ? GIANT_TAP : 0;
        return (_p.how == "bar" || _p.p > SHORT_P / 2) ? SHORT_TAP : SKATE_TAP;
    };

    static smooth = function(_p) { return (_p.p > SHORT_P / 2) ? short.rough : 1; };

    /// The closed way begins in a bend, and the ice carries a snake outwards there: only one that steers right goes in. Any other one gets
    /// no farther than the outer red line (and the other's tongue can't pull it in: that lets go).
    static keep_off = function(_p)
    {
        var _d = (_p.p > SHORT_P / 2) ? infinity : ahead(short.from, _p.p), _i = _p.pid;
        if (_d < -150 || _d > 90) { short.want[_i] = 0; return; }
        if (_p.state == "held") { short.want[_i] = 0; if (snakes[1 - _i].p > SHORT_P / 2) let_go(snakes[1 - _i]); }
        else if (_p.steer > 0) short.want[_i] = SHORT_WANT;
        else if (_p.steer < 0) short.want[_i] = 0;
        else if (short.want[_i] > 0) short.want[_i]--;
        if (short.want[_i] > 0) return;
        var _m = beside(_p.x, _p.y), _over = _m.side - _m.l.w / 2 + 10;
        if (_over <= 0) return;
        var _nx = -dsin(_m.l.ang), _ny = dcos(_m.l.ang), _out = _p.vx * _nx + _p.vy * _ny;
        if (_out > 0) { _p.vx -= _nx * _out; _p.vy -= _ny * _out; }
        _over = min(_over, max(1.5, _out));
        _p.x -= _nx * _over;
        _p.y -= _ny * _over;
    };

    /// The bars of the closed way, the deep snow beside it, and the pile on the island.
    static traps = function(_p, _sp)
    {
        if (_sp.short)
        {
            for (var _i = 0; _i < 2; _i++)
            {
                if (_p.z >= SHORT_BAR || abs(_sp.p - SHORT_P - short.bars[_i]) > 4) continue;
                // It falls back from it, and lies there.
                var _to = place(_sp.p - 24, clamp(_sp.r, SKATE_IN + 20, SKATE_OUT - 20));
                go_out(_p, "bar", _to[0], _to[1]);
                _p.stuck = SHORT_DOWN;
                if (_i == 1) _p.hop = 44;
                short.hit[_i] = 50;
                shake = 9;
                sound("bonk");
                sound("clank");
                spray(_p.x, _p.y, 14, make_colour_rgb(255, 206, 40), 3.6, 12);
                return true;
            }
            if (_sp.out > 0 && abs(_sp.side) > short.l.w / 2 + short.l.snow)
            {
                var _to = place(_sp.p, to_rules(sign(_sp.side) * (short.l.w / 2 + short.l.snow + 12), short.l));
                go_out(_p, "snow", _to[0], _to[1]);
                _p.stuck = SHORT_DEEP;
                return true;
            }
        }
        for (var _i = 0; _i < array_length(heaps); _i++)
        {
            var _h = heaps[_i];
            if (point_distance(_p.x, _p.y, _h.x, _h.y) > _h.r) continue;
            go_out(_p, "snow", _h.x, _h.y);
            return true;
        }
        return false;
    };
    static apart = function(_a, _b) { return abs(ahead(_a.p, _b.p)) > 300; };

    // ---------- The children, and the snowman ----------

    /// Where child _i is: the first three run to the fence, throw from there, and run back once the snowman is alive; the others build him:
    /// one round of that is rolling a ball to him, lifting it up, and running back for the next one.
    static kid_at = function(_i)
    {
        var _k = posts[_i], _q = kids.go * (1 - giant.wake);
        if (_i > 2)
        {
            var _c = child_time(_i);
            _q = (_c < 110) ? _c / 110 : ((_c < 140) ? 1 : 1 - (_c - 140) / 60);
            _q = lerp(_q, 0, giant.wake);
        }
        _q = _q * _q * (3 - 2 * _q);
        return [lerp(_k[0], _k[2], _q), lerp(_k[1], _k[3], _q)];
    };
    static child_time = function(_i) { return (phase == "ready") ? 0 : (t + _i * 67) mod 200; };
    static kids_over = function() { return giant.awake; };

    /// How much of the snowman stands, 0 to 1.
    static built = function() { return giant.awake ? 1 : clamp(snakes[leader()].dist / ((GIANT_LAP - 1) * lap_long), 0, 1); };

    /// Where snake _i will be in _time steps, if it just skates on: [how far along the round, how far from the middle]; undefined: not
    /// where the children throw to and the snowman reaches.
    static will_be = function(_i, _time)
    {
        var _p = snakes[_i];
        if (_p.state != "skate" || _p.safe_t > 0 || _p.knock_t > 0 || _p.slip_t > 0 || _p.p > SHORT_P / 2) return undefined;
        var _r = clamp(spot(_p.x, _p.y).r, SKATE_IN, SKATE_OUT), _to = _p.p, _v = point_distance(0, 0, _p.vx, _p.vy);
        for (var _k = 0; _k < 8; _k++) { var _l = look(_to); _to += _v * _time / 8 / max(0.4, 1 - from_rules(_r, _l) * _l.bend); }
        _to = _to mod lap_long;
        return (_to > giant.from && _to < giant.to) ? [_to, _r] : undefined;
    };
    static snow_aim = function(_time)
    {
        var _one = irandom(1);
        return will_be(_one, _time) ?? will_be(1 - _one, _time);
    };

    /// (A snake with snow in its eyes doesn't drift into the closed way.)
    static drift_to = function(_p) { return (abs(ahead(short.from, _p.p)) < 170) ? SKATE_MID : SKATE_OUT; };

    /// The snowman's step.
    static more = function()
    {
        var _g = giant;
        for (var _i = 0; _i < 2; _i++) if (short.hit[_i] > 0) short.hit[_i]--;
        if (_g.glee > 0) _g.glee--;
        if (!_g.awake)
        {
            // (The way past the children is shorter here than on rink 2: so they don't wait as long for the next one.)
            if (kids.wind <= 0 && kids.cd > 1) kids.cd--;
            if (winner >= 0 || lap_of(snakes[leader()]) < GIANT_LAP) return;
            _g.awake = true;
            _g.t = 0;
            // (From now on no more snowballs: those in the air fall apart.)
            for (var _i = 0; _i < array_length(snows); _i++) spray(snows[_i].x, snows[_i].y, 12, c_white, 2.4, snows[_i].z);
            snows = [];
            kids.wind = 0;
            sound("growl");
            chime("howl");
        }
        if (_g.wake < 1)
        {
            _g.wake = min(1, _g.wake + 1 / GIANT_WAKE);
            shake = max(shake, 4);
            if (t mod 4 == 0) spray(GIANT_X + random_range(-50, 50), GIANT_Y, 3, c_white, 3, random(150));
            if (_g.wake >= 1) { sound("smash"); shake = 14; }
            return;
        }
        _g.t++;
        if (winner >= 0 && (_g.state == "lift" || _g.state == "drop")) { _g.state = "back"; _g.t = 0; }
        switch (_g.state)
        {
            case "wait":
                if (winner >= 0) break;
                if (_g.cd > 0) { _g.cd--; break; }
                if (irandom(GIANT_MOOD - 1) > 0) break;
                _g.who = irandom(1);
                if (!prey(_g.who)) _g.who = 1 - _g.who;
                if (!prey(_g.who)) break;
                _g.state = "lift";
                _g.t = 0;
                fist_to(0, 0, 1);
                _g.arm = (_g.x < GIANT_X) ? -1 : 1;
                sound("growl");
                break;

            case "lift":
                fist_to(0, 0, 0.3);
                if (_g.t < GIANT_LIFT) break;
                // Now it stays over that place: whoever sees the ring can still get away.
                fist_to(random_range(-12, 12), random_range(-12, 12), 1);
                _g.state = "drop";
                _g.t = 0;
                sound("charge");
                break;

            case "drop":
                if (_g.t == GIANT_DROP - GIANT_FALL) sound("whip");
                if (_g.t < GIANT_DROP) break;
                strike();
                _g.state = "back";
                _g.t = 0;
                break;

            case "back":
                if (_g.t < 50) break;
                _g.state = "wait";
                _g.cd = 20;
                break;
        }
    };

    /// Whether he may touch snake _i: only once it has begun that round itself. And whether he can go for it now.
    static fair_game = function(_i) { return lap_of(snakes[_i]) >= GIANT_LAP; };
    static prey = function(_i) { return fair_game(_i) && will_be(_i, GIANT_LIFT + GIANT_DROP) != undefined; };

    /// The fist goes over the place where the snake he's after will be when it comes down (_on farther along, _out farther out; _much: 1: at once).
    static fist_to = function(_on, _out, _much)
    {
        var _g = giant, _to = will_be(_g.who, GIANT_DROP + ((_g.state == "lift") ? max(0, GIANT_LIFT - _g.t) : GIANT_LIFT));
        if (_to == undefined) return;
        var _l = look(_to[0] + _on), _far = _l.w / 2 - 14, _at = place(_to[0] + _on, to_rules(clamp(from_rules(_to[1], _l) + _out, -_far, _far), _l));
        _g.x = lerp(_g.x, _at[0], _much);
        _g.y = lerp(_g.y, _at[1], _much);
    };

    /// It hits the ice, and bursts into snow.
    static strike = function()
    {
        var _g = giant;
        shake = 16;
        sound("smash");
        chime("boom");
        spray(_g.x, _g.y, 46, c_white, 5.5, 8);
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i];
            if (_p.state == "out" || _p.safe_t > 0 || !fair_game(_i)) continue;
            // (Its head, or just behind that.)
            var _d = min(point_distance(_p.x, _p.y, _g.x, _g.y), point_distance(_p.segs[0][0], _p.segs[0][1], _g.x, _g.y));
            if (_d > GIANT_FIST) { if (_d < 90) tell(_p, choose("MISSED ME!", "TOO SLOW, FROSTY!", "PHEW!"), make_colour_rgb(160, 255, 140), 50); continue; }
            go_out(_p, "under", _p.x, _p.y);
            _p.fly = 4;
            _p.stuck = GIANT_UNDER;
            _g.taps[_i] = 0;
            _g.glee = 170;
        }
        if (_g.glee == 170) sound("oneup");
    };

    // ---------- Drawing ----------
    // The picture (spr_xmas_track) has all that lies flat, and what is behind it. What stands on the track comes in parts, so that a snake
    // can be before one and behind the next (spr_xmas_trackparts, see xmas_skate_track_parts). Both are twice as big as the screen, and
    // made for just this track: see "The third level" in art_src/make_xmas_art.py.

    /// Part _p of the sheet, moved by (_x, _y), _k its size.
    static draw_part = function(_p, _x = 0, _y = 0, _k = 1) { if (_p != undefined) draw_sprite_part_ext(spr_xmas_trackparts, 0, _p[0], _p[1], _p[2], _p[3], _x + _p[4] * _k, _y + _p[5] * _k, _k / 2, _k / 2, c_white, 1); };

    static draw_start = function() {};          // (it's in the picture)
    static draw_boards = function(_o) { draw_part(_o.part); };
    static draw_mound = function(_o) { draw_part(parts.mound[_o.look], _o.sx, _o.sy, _o.s); };
    static draw_podium = function(_o) { draw_part(parts.podium, _o.sx, _o.sy); };

    /// Half a bar of the closed way, and its post: the near one has a lamp.
    static draw_bar = function(_o)
    {
        var _n = _o.i * 2 + _o.near, _hit = short.hit[_o.i];
        draw_part(parts.post[_n]);
        draw_part(parts.bar[_n], 0, (_hit > 0) ? dsin(_hit * 47) * _hit * 0.07 : 0);
        if (!_o.near) return;
        var _on = (t div 24) mod 2 == 0;
        if (_on) { draw_set_alpha(0.35); draw_set_colour(make_colour_rgb(255, 170, 40)); draw_circle(_o.sx, _o.sy, 8, false); draw_set_alpha(1); }
        draw_set_colour(make_colour_rgb(42, 26, 48));
        draw_circle(_o.sx, _o.sy, 4.4, false);
        draw_set_colour(_on ? make_colour_rgb(255, 214, 90) : make_colour_rgb(190, 104, 30));
        draw_circle(_o.sx, _o.sy, 3.2, false);
        draw_set_colour(c_white);
    };

    /// The carousel (it only turns here).
    static move_carousel = function() { fair.turn = (fair.turn + fair.spin) mod 360; };
    static draw_merry = function(_o)
    {
        var _m = matrix_get(matrix_world);
        matrix_set(matrix_world, matrix_multiply(matrix_build(_o.sx, _o.sy, 0, 0, 0, 0, 0.82, 0.82, 1), _m));
        draw_carousel(0, 0);
        matrix_set(matrix_world, _m);
    };

    /// The VIPs in their own stand: the back, the second row, its floor, the first row, and the front with the sign.
    static draw_vip = function(_o)
    {
        for (var _row = 2; _row >= 0; _row--)
        {
            draw_part(parts.vip[2 - _row], _o.sx, _o.sy);
            for (var _i = 0; _i < array_length(vips); _i++) if (vips[_i].row == _row - 1) draw_fan(vips[_i], false);
        }
    };

    /// The penguins in the stand under the raised part. They rise as the snake in front goes by over them.
    static draw_crowd = function()
    {
        var _lead = snakes[leader()], _at = at(_lead.x, _lead.y), _by = _lead.state == "skate" && _lead.y < -200 && phase == "go";
        for (var _i = 0; _i < array_length(seats); _i++) draw_fan(seats[_i], _by && abs(_at[0] - seats[_i].x) < 50);
        if (cards.t <= 0) return;
        for (var _k = 0; _k < 3; _k++)
        {
            var _s = seats[clamp(cards.seats[_k], 0, array_length(seats) - 1)], _up = min(1, (130 - cards.t) / 8, cards.t / 8), _y = _s.y - 20 - 14 * _up;
            draw_set_alpha(_up);
            draw_set_colour(make_colour_rgb(42, 26, 48));
            draw_roundrect_ext(_s.x - 15, _y - 10, _s.x + 15, _y + 10, 5, 5, false);
            draw_set_colour(c_white);
            draw_roundrect_ext(_s.x - 13.4, _y - 8.4, _s.x + 13.4, _y + 8.4, 4, 4, false);
            draw_set_alpha(1);
            hud_text(_s.x, _y - 8, cards.text[_k], 0.4, fa_center, make_colour_rgb(255, 120, 110), _up);
        }
    };

    /// Balls of snow, each [x, y, how big] on the screen, that hang together: with one line round all of them.
    static draw_balls = function(_all)
    {
        for (var _i = 0; _i < array_length(_all); _i++) { var _b = _all[_i], _k = (max(0, _b[2]) + 1.8) / 95; draw_sprite_ext(spr_xmas_giant, 0, _b[0], _b[1], _k, _k, 0, c_white, 1); }
        for (var _i = 0; _i < array_length(_all); _i++) { var _b = _all[_i], _k = max(0, _b[2]) / 90; draw_sprite_ext(spr_xmas_giant, 1, _b[0], _b[1], _k, _k, 0, c_white, 1); }
    };

    /// His fist, _r big, the knuckles down.
    static draw_fist = function(_x, _y, _r)
    {
        if (_r < 1) return;
        draw_balls([[_x, _y - _r * 0.2, _r]]);
        draw_balls([[_x + _r * 0.78, _y + _r * 0.02, _r * 0.34]]);
        for (var _i = 0; _i < 4; _i++) draw_balls([[_x + (_i - 1.5) * _r * 0.5, _y + _r * (0.52 - 0.06 * abs(_i - 1.5)), _r * 0.35]]);
    };

    /// The snowman, from the first ball to his hat; and alive, with arms and fists of snow. (See draw_arm for the one he strikes with.)
    static draw_snowman = function(_o)
    {
        var _g = giant, _a = _g.wake, _m = built(), _x = _o.sx, _y = _o.sy, _big = 1 + 0.05 * _a;
        if (_a > 0 && _a < 1) _x += dsin(t * 67) * 3;
        var _q1 = clamp(_m / 0.35, 0, 1), _q2 = clamp((_m - 0.35) / 0.3, 0, 1), _q3 = clamp((_m - 0.65) / 0.2, 0, 1), _breath = dsin(t * 3) * 1.5 * _a;
        var _r1 = lerp(10, 44, _q1) * _big, _r2 = lerp(8, 33, _q2) * _big, _r3 = lerp(6, 25, _q3) * _big;
        var _lean = (_g.state == "lift" || _g.state == "drop") ? _g.arm * 7 : 0;
        var _y1 = _y - _r1 * 0.84, _y2 = _y1 - _r1 * 0.72 - _r2 * 0.62 - _breath, _y3 = _y2 - _r2 * 0.74 - _r3 * 0.66 - _breath, _x2 = _x + _lean * 0.6, _x3 = _x + _lean;
        draw_shadow(_x, _y, _r1 * 1.3);
        _g.neck = [_x2, _y2, _r2];
        draw_balls([[_x, _y1, _r1]]);
        // (Snow lies round his foot.)
        for (var _i = -1; _i <= 1; _i += 2) draw_part(parts.mound[1 + _i], _x + _i * _r1 * 0.72, _y + 3, _r1 / 62);
        // The arms: sticks, then snow.
        if (_m > 0.85 && _a < 0.5) for (var _k = -1; _k <= 1; _k += 2) draw_sprite_ext(spr_xmas_giant, 7, _x2 + _k * _r2 * 0.75, _y2 - 5, _k * 0.44, 0.44, _k * 8, c_white, 1);
        if (_q2 > 0) draw_balls([[_x2, _y2, _r2]]);
        if (_m > 0.75) for (var _i = 0; _i < 3; _i++) draw_sprite_ext(spr_xmas_giant, 8, _x2, _y2 - _r2 * 0.3 + _i * _r2 * 0.42, 0.038, 0.038, 0, c_white, 1);
        if (_a >= 0.5) for (var _k = -1; _k <= 1; _k += 2)
        {
            if (_k == _g.arm && _g.state != "wait") continue;
            var _q = (_a - 0.5) * 2, _cheer = (_g.glee > 0) ? abs(dsin(t * 9)) * 30 : 0, _arm = [];
            for (var _i = 0; _i <= 3; _i++) array_push(_arm, [_x2 + _k * (_r2 * 0.8 + _i * 7 * _q), _y2 - 8 + _i * 10 - _cheer * _i / 3, 11 * _q]);
            draw_balls(_arm);
            draw_fist(_x2 + _k * (_r2 + 24) * _q, _y2 + 32 - _cheer, 19 * _q);
        }
        var _s = _r3 / 90;
        if (_q3 > 0) draw_balls([[_x3, _y3, _r3]]);
        if (_m > 0.9)
        {
            // His face: friendly, until he's alive.
            draw_sprite_ext(spr_xmas_giant, (_a > 0.3) ? 3 : 2, _x3, _y3, _s, _s, 0, c_white, 1);
            draw_sprite_ext(spr_xmas_giant, 4, _x3, _y3, ((_g.arm == 1) ? 1 : -1) * _s, _s, 0, c_white, 1);
        }
        if (_m > 0.95)
        {
            // A scarf, and a top hat.
            draw_sprite_ext(spr_xmas_giant, 5, _x3, _y3 + 1, _s, _s, dsin(t * 4) * 1.5, c_white, 1);
            draw_sprite_ext(spr_xmas_giant, 6, _x3, _y3 - _r3 * 0.74, _s * 1.02, _s * 1.02, (_a > 0 && _a < 1) ? dsin(t * 31) * 8 : 0, c_white, 1);
        }
        if (_g.awake && _a < 1 && (t div 6) mod 3 != 0) hud_text(_x, _y3 - 86, "HE'S ALIVE!", 0.7, fa_center, make_colour_rgb(255, 120, 60));
    };

    /// Where his fist will come down: a shadow that gets darker, and a ring, red as soon as it stays there.
    static draw_ring = function()
    {
        var _g = giant;
        if (_g.state != "lift" && _g.state != "drop") return;
        var _set = _g.state == "drop", _q = _set ? _g.t / GIANT_DROP : 0;
        draw_set_colour(make_colour_rgb(24, 20, 80));
        draw_set_alpha(_set ? lerp(0.25, 0.6, _q) : 0.18);
        draw_primitive_begin(pr_trianglefan);
        for (var _i = 0; _i <= 24; _i++) { var _r = GIANT_FIST * lerp(0.6, 1, _q), _a = at(_g.x + dcos(_i * 15) * _r, _g.y + dsin(_i * 15) * _r); draw_vertex(_a[0], _a[1]); }
        draw_primitive_end();
        draw_set_colour(_set ? make_colour_rgb(255, 60, 50) : c_white);
        draw_set_alpha(((t div 4) mod 2 == 0) ? 1 : 0.6);
        var _u = GIANT_FIST + (_set ? 0 : 20 * (1 - _g.t / GIANT_LIFT));
        for (var _i = 0; _i < 24; _i++) { var _a = at(_g.x + dcos(_i * 15) * _u, _g.y + dsin(_i * 15) * _u), _b = at(_g.x + dcos(_i * 15 + 15) * _u, _g.y + dsin(_i * 15 + 15) * _u); draw_line_width(_a[0], _a[1], _b[0], _b[1], _set ? 4 : 2.5); }
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };

    /// The arm he strikes with: it grows out of his shoulder as far as the snake is.
    static draw_arm = function()
    {
        var _g = giant;
        if (_g.wake < 1 || _g.state == "wait") return;
        var _x1 = _g.neck[0] + _g.arm * _g.neck[2] * 0.8, _y1 = _g.neck[1] - 6, _rest = [_x1 + _g.arm * 24, _y1 + 38], _up = at(_g.x, _g.y, 120), _down = at(_g.x, _g.y, 14), _x2, _y2, _r = 30;
        if (_g.state == "lift") { var _q = _g.t / GIANT_LIFT; _q = _q * _q * (3 - 2 * _q); _x2 = lerp(_rest[0], _up[0], _q); _y2 = lerp(_rest[1], _up[1], _q) - dsin(180 * _q) * 40; _r = lerp(19, 38, _q); }
        else if (_g.state == "drop")
        {
            var _q = clamp((_g.t - GIANT_DROP + GIANT_FALL) / GIANT_FALL, 0, 1), _ready = clamp(_g.t / (GIANT_DROP - GIANT_FALL), 0, 1);
            _x2 = _up[0] + dsin(t * 83) * 1.6 * _ready * (1 - _q);
            _y2 = lerp(_up[1] - _ready * 16, _down[1], _q * _q);
            _r = lerp(38, 32, _q);
        }
        else
        {
            // The fist has burst: a new arm grows.
            var _q = _g.t / 50;
            _x2 = lerp(_x1, _rest[0], _q);
            _y2 = lerp(_y1, _rest[1], _q);
            _r = 19 * _q;
        }
        var _long = point_distance(_x1, _y1, _x2, _y2), _n = max(2, ceil(_long / 13)), _bow = min(50, _long * 0.3);
        var _all = [];
        for (var _i = 0; _i < _n; _i++) { var _q = _i / _n; array_push(_all, [lerp(_x1, _x2, _q), lerp(_y1, _y2, _q) - dsin(180 * _q) * _bow, lerp(11, _r * 0.55, _q)]); }
        draw_balls(_all);
        draw_fist(_x2, _y2, _r);
    };

    /// Snake _p under the snow: a flat heap, its hat on that, and the tip of its tail.
    static draw_under = function(_p)
    {
        var _sn = obj_game.xmas.snakes[_p.who], _a = at(_p.x, _p.y), _s = _a[2], _x = _a[0], _y = _a[1] + 14 * _s, _tap = giant.taps[_p.pid], _move = dsin(t * 11) * 2 * _s;
        draw_sprite_ext(_sn.tail, 0, _x - 34 * _s, _y - (16 + dsin(t * 13) * 4) * _s, 0.9 * _s, 0.9 * _s, 30 + dsin(t * 13) * 20, c_white, 1);
        draw_sprite_ext(spr_xmas_heap, 0, _x, _y, 0.56 * _s, 0.42 * _s + _move * 0.004, 0, c_white, 1);
        draw_sprite_ext(spr_xmas_hat, _p.who, _x + 6 * _s, _y - 36 * _s - _move, _s, _s, 8, c_white, 1);
        if (_tap >= GIANT_TAPS || winner >= 0) return;
        draw_tap(_p, _x, _y - 78 * _s);
        for (var _i = 0; _i < GIANT_TAPS; _i++) { draw_set_colour((_i < _tap) ? make_colour_rgb(120, 230, 110) : make_colour_rgb(70, 80, 110)); draw_circle(_x + (_i - (GIANT_TAPS - 1) / 2) * 9, _y + 7, 3.2, false); }
        draw_set_colour(c_white);
    };

    /// Child _i.
    static draw_child = function(_i)
    {
        var _k = kids, _g = giant, _w = kid_at(_i), _a = at(_w[0], _w[1]), _s = 0.68 * _a[2] * size, _n = t + _i * 37, _up = false, _hop = max(0, dsin(_n * 5)) * 1.5, _ball = 0, _high = false, _glee = _g.glee > 0;
        if (_i < 3) for (var _j = 0; _j < 2; _j++) if (snakes[_j].slip == 2 && snakes[_j].slip_t > 0) _glee = true;
        if (_glee) { _up = true; _hop = abs(dsin(_n * 14)) * 9; }
        else if (_g.awake) { if (_g.wake < 1) _hop = abs(dsin(_n * 18)) * 5; }
        else if (_i > 2)
        {
            var _c = child_time(_i);
            if (_c < 110) _ball = 0.6 + _c / 110; else if (_c < 140) { _up = true; _high = true; _ball = 1.6; } else _hop = abs(dsin(_n * 18)) * 4;
        }
        else if (_k.go < 1) _hop = abs(dsin(_n * 18)) * 5;
        else if (_k.wind > 0 && _k.who == _i) { _up = true; _high = true; _ball = 1; _hop = (1 - _k.wind / SKATE_BALL_WIND) * 4; }
        draw_shadow(_a[0], _a[1], 10, 0.22);
        draw_sprite_ext(spr_xmas_chick, ((_i mod 2) * 2) + (_up ? 1 : 0), _a[0], _a[1] - _hop, _s, _s, 0, c_white, 1);
        if (_ball > 0) draw_sprite_ext(spr_xmas_snowball, 0, _a[0] + (_high ? 0 : 6 + 5 * _ball), _a[1] - _hop - (_high ? 24 + 4 * _ball : 4 * _ball), 0.5 * _ball, 0.5 * _ball, _n * 6, c_white, 1);
    };

    /// The track with all that is on it.
    static draw_rink = function()
    {
        draw_sprite_ext(spr_xmas_track, 0, 0, 0, SKATE_W / sprite_get_width(spr_xmas_track), SKATE_H / sprite_get_height(spr_xmas_track), 0, c_white, 1);
        draw_wheel(318, 62, 0.52);
        draw_crowd();
        draw_part(parts.under);
        draw_ice();
        for (var _i = 0; _i < 2; _i++) if (snakes[_i].state != "out" && !snowy(spot(snakes[_i].x, snakes[_i].y))) draw_mirror(snakes[_i]);
        draw_ring();

        // What moves, among what stands there (already in order), from far to near.
        var _all = [];
        for (var _i = 0; _i < 2; _i++) array_push(_all, { y: snakes[_i].y, f: draw_skater, a: snakes[_i] });
        for (var _i = 0; _i < array_length(mugs); _i++) if (mugs[_i].fly <= 0) array_push(_all, { y: mugs[_i].y, f: draw_mug, a: mugs[_i] });
        for (var _i = 0; _i < array_length(posts); _i++) array_push(_all, { y: kid_at(_i)[1], f: draw_child, a: _i });
        for (var _i = 0; _i < array_length(snows); _i++) array_push(_all, { y: snows[_i].y, f: draw_snow, a: snows[_i] });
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
        draw_arm();
        if (giant.glee > 0 && (giant.glee div 8) mod 4 != 0) for (var _i = 2; _i < 5; _i += 2) { var _w = kid_at(_i), _a = at(_w[0], _w[1]); hud_text(_a[0], _a[1] - 50, "HOORAY!", 0.5, fa_center, make_colour_rgb(255, 230, 120)); }
        for (var _i = 0; _i < array_length(mugs); _i++) if (mugs[_i].fly > 0) draw_flying(mugs[_i]);
        draw_bits();
        for (var _i = 0; _i < 2; _i++) draw_note(snakes[_i]);
    };

    // The closed way: where it leaves the track, and where it comes back to it.
    for (var _i = 0, _was = false, _n = array_length(short.at); _i < _n; _i++)
    {
        var _m = beside(short.at[_i].x, short.at[_i].y), _is = _m.side > _m.l.w / 2;
        if (_is && !_was) { short.i1 = _i; short.from = _m.p; }
        if (_is) { short.i2 = _i; short.to = _m.p; }
        _was = _is;
    }
    short.long = (short.i2 - short.i1) * 5;
    short.bars = [SHORT_FROM, short.long - SHORT_FROM];

    // Beside the middle line, _side from it (more than 0: outwards), at no. _i of it: [x, y].
    static edge = function(_i, _side)
    {
        // (In a tight bend the inner side doesn't go past the middle of the bend: there the line would turn back on itself.)
        var _q = line.at[_i];
        if (_side * _q.bend > 0.9) _side = 0.9 / _q.bend;
        return [_q.x - dsin(_q.ang) * _side, _q.y + dcos(_q.ang) * _side];
    };
    // The pile on the island, where that is widest.
    for (var _i = line.split1, _wide = 0; _i <= line.split2; _i++)
    {
        var _q = line.at[_i];
        if (_q.gap < max(0.4, _wide)) continue;
        _wide = _q.gap;
        var _to = edge(_i, (_q.low - _q.up) / 2);
        heaps = [{ x: _to[0], y: _to[1], r: TRACK_HEAP }];
    }

    // What stands there, from far to near.
    things = [];
    parts = xmas_skate_track_parts();
    for (var _k = 0; _k < 2; _k++) for (var _i = 0; _i < line.n; _i += 4)
    {
        var _q = line.at[min(_i + 2, line.n - 1)], _part = parts.boards[_k][_i div 4];
        if (_part != undefined) array_push(things, { y: edge(min(_i + 2, line.n - 1), (_k * 2 - 1) * (_q.w / 2 + _q.snow + TRACK_BOARD))[1], f: draw_boards, part: _part });
    }
    var _put = function(_x, _y, _f) { var _a = at(_x, _y); array_push(things, { y: _y, f: _f, sx: _a[0], sy: _a[1] }); };
    _put(GIANT_X, GIANT_Y, draw_snowman);
    _put(350, 76, draw_merry);
    _put(48, 118, draw_podium);
    _put(48, 366, draw_vip);
    // Piles of snow: the one on the island, and all along the closed way.
    var _pile = function(_x, _y, _s, _look) { var _a = at(_x, _y); array_push(things, { y: _y, f: draw_mound, sx: _a[0], sy: _a[1] + 3, s: _s * _a[2], look: _look }); };
    for (var _i = 0; _i < array_length(heaps); _i++) _pile(heaps[_i].x, heaps[_i].y + 6, 1.08, 0);
    for (var _i = short.i1 - 10; _i <= short.i2 + 10; _i += 6) for (var _k = -1; _k <= 1; _k += 2)
    {
        if (_i < 0 || _i >= array_length(short.at)) continue;
        var _q = short.at[_i], _off = _k * (short.l.w / 2 + SHORT_SNOW + 12), _x = _q.x - dsin(_q.ang) * _off, _y = _q.y + dcos(_q.ang) * _off, _m = beside(_x, _y);
        if (_m.side > _m.l.w / 2 + _m.l.snow + TRACK_BOARD + 12) _pile(_x, _y + 4, 0.72 + ((_i * 7) mod 5) * 0.05, (_i div 6) mod 3);
    }
    // The two bars, each in two halves: a snake is between them.
    for (var _i = 0; _i < 2; _i++) for (var _k = -1; _k <= 1; _k += 2)
    {
        var _m = place(SHORT_P + short.bars[_i], SKATE_MID), _off = _k * (short.l.w / 2 + 4), _top = at(_m[0] - dsin(_m[2]) * _off, _m[1] + dcos(_m[2]) * _off, SHORT_BAR + 7);
        array_push(things, { y: _m[1] + _k * 16, f: draw_bar, i: _i, near: (_k > 0) ? 1 : 0, sx: _top[0], sy: _top[1] });
    }
    array_sort(things, function(_a, _b) { return sign(_a.y - _b.y); });
    // The penguins: the stand under the raised part, and the VIPs' (from its foot's middle), both as full as the rules say.
    seats = xmas_skate_seats(rules.stand[0] + 10, rules.stand[1] - 10, rules.stand[2] - 10, rules.stand[3], 5, 18, 23, 0.62, rules.fill);
    vips = xmas_skate_seats(-88, 88, -9, 2, 0, 17, 25, 0.66, rules.fill);
    var _foot = at(48, 366);
    for (var _i = 0; _i < array_length(vips); _i++) { vips[_i].x += _foot[0]; vips[_i].y += _foot[1]; }

    // The children: three at the inner boards of the left bend (from beside the snowman), and three who build him: [x, y] from, and to.
    for (var _i = 0; _i < 3; _i++)
    {
        var _k = round((giant.from + 110 + _i * 55) / line.step), _q = line.at[_k], _e = edge(_k, -(_q.w / 2 + _q.snow + TRACK_BOARD + 16));
        array_push(posts, [GIANT_X - 74 - _i * 18, GIANT_Y - 40 + _i * 14, _e[0], _e[1]]);
    }
    array_push(posts, [GIANT_X + 108, GIANT_Y - 56, GIANT_X + 58, GIANT_Y - 4], [GIANT_X + 96, GIANT_Y + 22, GIANT_X + 50, GIANT_Y + 14], [GIANT_X - 60, GIANT_Y - 88, GIANT_X - 56, GIANT_Y - 6]);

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
    rules.holes = xmas_skate_levels()[_level].holes;
    repeat (rules.holes) new_ice();
}
