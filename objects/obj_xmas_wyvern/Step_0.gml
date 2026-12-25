var _g = obj_game;
if (_g.state != "play" || !instance_exists(obj_xmas_skyzone)) exit;
t++;
if (net_mirror())
{
    // Online, the joiner's copy the host's (see scr_xmas_net).
    x = lerp(x, net_tx, 0.4);
    y = lerp(y, net_ty, 0.4);
    if (quote_t > 0) quote_t--;
    if (flee) flee_t++;
    exit;
}
if (parry_t > 0) parry_t--;
if (parry_cd > 0) parry_cd--;
if (quote_t > 0) quote_t--;
if (avoid_t > 0) avoid_t--;
if (avoid_cd > 0) avoid_cd--;
if (flee)
{
    // A tumble first, then up and away.
    flee_t++;
    x += dir * min(8, 2 + flee_t * 0.2);
    y += (flee_t < 12) ? 2 : -min(7, (flee_t - 12) * 0.35);
    if (y < obj_xmas_skyzone.floor_y - 560) instance_destroy();
    exit;
}
var _z = obj_xmas_skyzone;
x += dir * spd * ((parry_t > 0) ? 0.4 : 1);
avoid_y = (avoid_t > 0) ? approach(avoid_y, avoid_to, 10) : approach(avoid_y, 0, 2.5);
if (avoid_t > 12) part_particles_create_colour(_g.ps, x - dir * random_range(10, 60), y + random_range(-12, 12), _g.pt_spark, c_white, 2);
y = base_y + sin(t * 0.05) * 10 + avoid_y;
if ((dir > 0 && x > _z.x2 - 60) || (dir < 0 && x < _z.x + 60)) dir = -dir;
if (quote_t == 0 && irandom(700) == 0) speak(["LOOK AT MY ORNAMENT!", "I'M SIMPLY DAZZLING!", "FINDERS KEEPERS!", "NO PHOTOS, PLEASE!"]);
