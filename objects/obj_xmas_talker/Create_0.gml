/// A sign, a snowman or anybody else with something to say when a snake comes near. Its
/// Creation Code: lines = ["FIRST", "THEN THIS"]; and its look, if not a sign:
/// sprite_index = spr_xmas_snowman;
image_speed = 0;
if (!variable_instance_exists(id, "lines")) lines = ["..."];
if (!variable_instance_exists(id, "reach")) reach = 120;
