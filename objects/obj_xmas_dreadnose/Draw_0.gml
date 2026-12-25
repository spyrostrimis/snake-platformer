var _g = obj_game;
var _t = _g.frame;
var _foot = y + hh;
var _img = asleep ? 7 : image_index;
var _flash = flash_white();
// The glow of the lair, behind him.
if (shield > 0)
{
    gpu_set_blendmode(bm_add);
    draw_circle_colour(home_x, foot_y - 40, 190, make_colour_rgb(20, 60, 70), c_black, false);
    gpu_set_blendmode(bm_normal);
}
// From the second third on, he burns with cold.
if (phase >= 2 && !asleep)
{
    gpu_set_blendmode(bm_add);
    draw_circle_colour(x, y, 100 + sin(_t * 0.2) * 10, (phase == 3) ? make_colour_rgb(110, 20, 50) : make_colour_rgb(20, 50, 100), c_black, false);
    gpu_set_blendmode(bm_normal);
}
var _breath = asleep ? 1 + sin(_t * 0.04) * 0.025 : 1;
var _shake = (state == "aim" && active) ? random_range(-1.5, 1.5) : 0;
if (_flash) gpu_set_fog(true, c_white, 0, 0);
draw_sprite_ext(sprite_index, _img, x + _shake, _foot, facing, _breath, 0, c_white, 1);
if (_flash) gpu_set_fog(false, c_white, 0, 0);

if (shield > 0)
{
    // His magic lair: a dome of northern lights, with curtains of them up into the sky.
    // (A piece of night first, so the lights shine on the snowy hills behind.)
    var _r = DREAD_SHIELD;
    var _night = make_colour_rgb(14, 12, 54);
    draw_primitive_begin(pr_trianglefan);
    draw_vertex_colour(home_x, foot_y - 60, _night, 0.35 * shield);
    for (var _i = 0; _i <= 36; _i++) draw_vertex_colour(home_x + lengthdir_x(_r, _i * 5), foot_y + lengthdir_y(_r * 1.1, _i * 5), _night, 0.85 * shield);
    draw_primitive_end();
    gpu_set_blendmode(bm_add);
    for (var _c = 0; _c < 3; _c++)
    {
        draw_primitive_begin(pr_trianglestrip);
        for (var _i = 0; _i <= 36; _i++)
        {
            var _a = 180 - _i * 5;
            var _w = sin(_t * 0.03 + _i * 0.5 + _c * 2) * 7;
            var _ca = cos(degtorad(_a)), _sa = sin(degtorad(_a));
            var _col = make_colour_hsv(((88 + _c * 52 + sin(_t * 0.02 + _i * 0.3) * 24) + 256) mod 256, 215, 235);
            var _al = 0.34 + 0.2 * sin(_t * 0.05 + _i * 0.8 + _c * 1.7);
            draw_vertex_colour(home_x + _ca * (_r - 34 - _c * 14 + _w), foot_y - _sa * (_r * 1.1 - 34 - _c * 14 + _w), _col, 0);
            draw_vertex_colour(home_x + _ca * (_r + _w * 0.3), foot_y - _sa * (_r * 1.1 + _w * 0.3), _col, _al);
        }
        draw_primitive_end();
        // The curtains.
        draw_primitive_begin(pr_trianglestrip);
        for (var _i = 0; _i <= 24; _i++)
        {
            var _q = _i / 24 * 2 - 1;
            var _x = home_x + _q * _r;
            var _low = foot_y - sqrt(max(0, 1 - _q * _q)) * _r * 1.1;
            var _col = make_colour_hsv(((84 + _c * 40 + _i * 3 + sin(_t * 0.02 + _i * 0.4) * 20) + 256) mod 256, 200, 255);
            var _al = 0.12 + 0.12 * sin(_t * 0.04 + _i * 0.9 + _c * 2.2);
            draw_vertex_colour(_x, _low, _col, max(0, _al));
            draw_vertex_colour(_x + sin(_t * 0.02 + _i * 0.35 + _c) * 24, _low - 150 - 40 * sin(_i * 0.7 + _t * 0.03 + _c), _col, 0);
        }
        draw_primitive_end();
    }
    gpu_set_blendmode(bm_normal);
    draw_set_colour(make_colour_rgb(210, 255, 240));
    for (var _i = 0; _i < 14; _i++)
    {
        var _a = (_i * 53 + _t * 0.25) mod 180;
        draw_set_alpha(0.4 + 0.5 * abs(sin(_t * 0.06 + _i)));
        draw_circle(home_x + lengthdir_x(_r, _a), foot_y + lengthdir_y(_r * 1.1, _a), 1.8, false);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
    if (_g.state == "play")
    {
        hud_text(home_x, foot_y - 262 + sin(_t * 0.04) * 4, "IT IS NOT A CHRISTMAS,", 0.62, fa_center, make_colour_rgb(190, 255, 225));
        hud_text(home_x, foot_y - 234 + sin(_t * 0.04 + 0.4) * 4, "WITHOUT A CHRISTMAS TREE", 0.62, fa_center, make_colour_rgb(190, 255, 225));
        speech_bubble(home_x + 40 * facing, foot_y - 112, (_t div 70) mod 2 == 0 ? "ZZZ..." : "ZZZ... NAUGHTY LIST...", make_colour_rgb(110, 30, 60));
    }
}
else if (quote_t > 0) speech_bubble(x + facing * 40, y - 104, quote, make_colour_rgb(140, 20, 40));
