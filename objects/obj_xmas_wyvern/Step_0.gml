var _g = obj_game;
if (_g.state != "play" || !instance_exists(obj_xmas_skyzone)) exit;
t++;
if (parry_t > 0) parry_t--;
if (parry_cd > 0) parry_cd--;
if (quote_t > 0) quote_t--;
if (flee)
{
    x += dir * 6;
    y -= 3;
    if (y < -100) instance_destroy();
    exit;
}
var _z = obj_xmas_skyzone;
x += dir * spd * ((parry_t > 0) ? 0.4 : 1);
y = base_y + sin(t * 0.04) * 10;
if ((dir > 0 && x > _z.x2 - 60) || (dir < 0 && x < _z.x + 60)) dir = -dir;
if (quote_t == 0 && irandom(700) == 0) speak(["LOOK AT MY ORNAMENT!", "I'M SIMPLY DAZZLING!", "FINDERS KEEPERS!", "NO PHOTOS, PLEASE!"]);
