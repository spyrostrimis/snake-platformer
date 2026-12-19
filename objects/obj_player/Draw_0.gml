/// The snake: body segments along the head's path, then the head, then the tongue.
/// While hurt it blinks; as a ball it is one rolling coil.

pow_draw();      // a boss's blow: the red star, behind the snake
if (hidden) exit;
if (invuln > 0 && (invuln div 4) mod 2 == 0) exit;
var _g = obj_game;
// Something it says (above the SNUG! / SLING! call when curled up or a bow).
if (talk_t > 0) speech_bubble(x, y - ((snug == "snug" || snug == "hold" || sling == "bow") ? 84 : 30), talk, skin.colour);

// SNUG-ATTACK: Sockee's call, his C and the fling. (Peto caught or flung is his ball.)
if (snug == "call") snug_draw_call();
if (snug == "snug" || snug == "hold") { snug_draw_c(); snug_draw_call(); exit; }
if (snug == "fling") { snug_draw_fling(); exit; }
// THE SLINGSHOT: Peto's call, Peto as the bow, Sockee as the arrow.
if (sling == "call") sling_draw_call();
if (sling == "bow" || sling == "loose") { sling_draw_bow(); if (sling == "bow") sling_draw_call(); exit; }
if (sling == "nocked" || sling == "flying") { sling_draw_arrow(); exit; }

if (ball)
{
    // A boosting ball glows in the snake's colour.
    if (boost_t > 0)
    {
        draw_set_colour(skin.colour);
        draw_set_alpha(0.35 + 0.15 * sin(_g.frame * 0.8));
        draw_circle(x, y - 4, 20, false);
        draw_set_alpha(1);
    }
    draw_sprite_ext(skin.ball, 0, x, y - 4, 1, 1, ball_angle, c_white, 1);
    parry_draw_glow();
    exit;
}

// Body: from the tail forward, so the segments nearest the head are on top.
var _moving = abs(vx) > 0.3 && on_ground;
var _n = body_len;
// Out of a scorched egg: sooty for a while.
var _soot = (smoke_t > 0) ? merge_colour(c_white, make_colour_rgb(90, 84, 80), min(1, smoke_t / 90) * 0.7) : c_white;
var _bob = (on_ground && abs(vx) > 0.5) ? sin(_g.frame * 0.4) : 0;
// Parrying: the tail curls round the head as a shield, so the head goes under it.
var _shield = parry_t > 0;
if (_shield) draw_sprite_ext(skin.head, image_index, x, y - 3, facing, 1, 0, _soot, 1);
for (var _k = _n; _k >= 1; _k--)
{
    var _p = segs[_k - 1];
    var _wiggle = _moving ? sin(_g.frame * 0.35 + _k * 1.1) * 1.5 : 0;
    var _scale = 1 - (_k / (_n + 2)) * 0.45;
    // A swallowed egg: a bulge that travels from the neck to the tail.
    if (gulp_t > 0 && _k == clamp(ceil((1 - gulp_t / 45) * _n), 1, _n)) _scale *= 1.45;
    if (_k == _n)
    {
        draw_sprite_ext(skin.tail, 0, _p[0], _p[1] + _wiggle, _scale + 0.2, _scale + 0.2, 0, _soot, 1);
        // Bitten by Big Cheese: a sticking plaster on the tail (no dashing till it heals).
        if (bitten_t > 0)
        {
            draw_set_colour(make_colour_rgb(250, 220, 180));
            draw_rectangle(_p[0] - 7, _p[1] - 3, _p[0] + 7, _p[1] + 3, false);
            draw_set_colour(make_colour_rgb(200, 150, 110));
            draw_rectangle(_p[0] - 2, _p[1] - 3, _p[0] + 2, _p[1] + 3, false);
            draw_set_colour(c_white);
        }
        if (copter)
        {
            // The tail spins like a propeller to glide down gently.
            var _spin = _g.frame * 0.9;
            draw_set_colour(make_colour_rgb(150, 230, 110));
            draw_set_alpha(0.75);
            draw_ellipse(_p[0] - 14 * abs(cos(_spin)), _p[1] - 16, _p[0] + 14 * abs(cos(_spin)), _p[1] - 10, false);
            draw_set_alpha(1);
        }
    }
    else draw_sprite_ext(skin.body, 0, _p[0], _p[1] + _wiggle, _scale, _scale, 0, _soot, 1);
}

// Head (facing left or right), with a little bob while running.
if (!_shield) draw_sprite_ext(skin.head, image_index, x, y - 3 + _bob, facing, 1, 0, _soot, 1);
// The tail shield's glow (or the safe time's ring after a block).
parry_draw_glow();
// Out of a scorched egg: a firefighter's helmet.
if (firehat) draw_sprite_ext(spr_firehat, 0, x - facing * 4, y - 14 + _bob, facing, 1, 0, c_white, 1);
// With two players, a small P1 / P2 tag above the head.
if (_g.players_n == 2 && snug != "call" && sling != "call") hud_text(x, y - 40, "P" + string(pid + 1), 0.3, fa_center, skin.colour);   // (the SNUG! call shows there instead)

// Stuck in honey: golden goo over its head and back, dripping.
if (honey_t > 0)
{
    var _hx = x;
    var _hy = y - 3;
    draw_set_colour(make_colour_rgb(255, 184, 26));
    draw_set_alpha(0.85);
    draw_circle(_hx, _hy - 10, 11, false);
    draw_circle(_hx - facing * 9, _hy - 4, 8, false);
    for (var _k = 0; _k < 3 && _k < body_len; _k++) draw_circle(segs[_k][0], segs[_k][1] - 4, 7, false);
    for (var _d = 0; _d < 3; _d++)
    {
        var _dx = _hx - 8 + _d * 8;
        var _dl = 4 + ((_g.frame div 6 + _d * 3) mod 7);
        draw_line_width(_dx, _hy - 4, _dx, _hy + _dl, 3);
        draw_circle(_dx, _hy + _dl, 2.2, false);
    }
    draw_set_alpha(1);
    draw_set_colour(make_colour_rgb(255, 244, 176));
    draw_ellipse(_hx - 7, _hy - 18, _hx - 1, _hy - 14, false);
    draw_set_colour(c_white);
}

// Tongue: a long pink ribbon with a forked tip.
if (tongue_len > 0)
{
    var _mx = mouth_x();
    var _my = mouth_y();
    var _tx = _mx + facing * tongue_len;
    draw_set_colour(make_colour_rgb(140, 10, 40));
    draw_line_width(_mx, _my, _tx, _my, 5);
    draw_set_colour(make_colour_rgb(255, 90, 130));
    draw_line_width(_mx, _my - 1, _tx, _my - 1, 3);
    draw_line_width(_tx, _my, _tx + facing * 7, _my - 5, 3);
    draw_line_width(_tx, _my, _tx + facing * 7, _my + 5, 3);
}
