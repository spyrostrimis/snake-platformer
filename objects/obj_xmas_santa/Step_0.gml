var _g = obj_game;
if (_g.state != "play" && _g.state != "title" && _g.state != "credits") exit;
t++;
x += 5.2;
y = start_y + sin(t * 0.05) * 10;
image_index = (t div 7) mod 2;
if (_g.state == "play")
{
    if (t == 20) xmas_sfx("jingle");
    if (t == 62) xmas_sfx("hoho");
    if (!net_mirror() && t > 60 && t >= next_t && dropped < 4 && good_drop())
    {
        dropped++;
        next_t = t + 34;
        _g.net_spawned(xmas_make(x - 70, y + 34, obj_gem), "gem");      // (obj_xmas_ctrl floats it down)
    }
}
if (_g.frame mod 3 == 0) part_particles_create_colour(_g.ps, x - 110, y + 30, _g.pt_spark, make_colour_hsv(irandom(255), 120, 255), 1);
if (t > 400) instance_destroy();
