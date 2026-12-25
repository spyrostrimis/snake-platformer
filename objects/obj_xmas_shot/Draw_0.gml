if (hostile)
{
    gpu_set_blendmode(bm_add);
    draw_circle_colour(x, y, 26, make_colour_rgb(200, 40, 50), c_black, false);
    gpu_set_blendmode(bm_normal);
}
draw_sprite_ext(sprite_index, 0, x, y, size, size, image_angle, hostile ? make_colour_rgb(255, 170, 170) : c_white, 1);
