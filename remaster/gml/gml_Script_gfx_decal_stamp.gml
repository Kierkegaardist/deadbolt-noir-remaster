// DEADBOLT: Noir Remaster - stamp a persistent mark or debris burst into the world.
// argument[0] kind: 0 bullet crater, 1 blast scorch, 2 blood splatter (+ maybe drip), 3 glass shard burst,
//                   4 wood splinter burst, 5 spent brass shell, 6 electric spark shower (internal)
// argument[1] x, argument[2] y, optional argument[3] dir (degrees), optional argument[4] size/scale (1 = normal),
// optional argument[5] colour (blood only).
var tk = argument[0];
var tx = argument[1];
var ty = argument[2];
var thas_dir = (argument_count > 3);
var tdir = random(360);
if (thas_dir)
    tdir = argument[3];
var tsz = 1;
if (argument_count > 4)
    tsz = argument[4];
var tcol = make_color_rgb(108, 11, 11);
if (argument_count > 5)
    tcol = argument[5];
if (tk == 0 || tk == 1)
{
    var tj = global.gfx_dec_i;
    global.gfx_dec_i = (tj + 1) mod global.gfx_dec_max;
    global.gfx_dec_t[tj] = 1;
    global.gfx_dec_x[tj] = tx;
    global.gfx_dec_y[tj] = ty;
    global.gfx_dec_k[tj] = tk;
    global.gfx_dec_a[tj] = random(360);
    if (tk == 0)
        global.gfx_dec_s[tj] = tsz * random_range(1.4, 2.4);
    else
        global.gfx_dec_s[tj] = tsz * random_range(16, 22);
}
else if (tk == 2)
{
    var tb = global.gfx_bld_i;
    global.gfx_bld_i = (tb + 1) mod global.gfx_bld_max;
    var tbs = tsz * random_range(1.6, 3.2);
    global.gfx_bld_t[tb] = 1;
    global.gfx_bld_x[tb] = tx;
    global.gfx_bld_y[tb] = ty;
    global.gfx_bld_s[tb] = tbs;
    global.gfx_bld_dir[tb] = tdir;
    global.gfx_bld_c[tb] = tcol;
    global.gfx_bld_wet[tb] = 1;
    global.gfx_bld_seed[tb] = irandom(9999);
    global.gfx_bld_drip_len[tb] = 0;
    global.gfx_bld_drip_max[tb] = 0;
    global.gfx_bld_drip_x[tb] = 0;
    if (random(1) < 0.4)
    {
        global.gfx_bld_drip_max[tb] = random_range(8, 30) * clamp(tsz, 0.6, 1.6);
        global.gfx_bld_drip_x[tb] = random_range(-tbs * 0.6, tbs * 0.6);
    }
}
else if (tk == 3 || tk == 4 || tk == 6)
{
    var tdk = 0;
    var tcnt = irandom_range(6, 10);
    var tspd = 3.2;
    var tlife = 600;
    if (tk == 4)
    {
        tdk = 1;
        tcnt = irandom_range(4, 7);
        tspd = 2.6;
    }
    else if (tk == 6)
    {
        tdk = 2;
        tcnt = irandom_range(3, 6);
        tspd = 1.8;
        tlife = 40;
    }
    tcnt = round(tcnt * clamp(tsz, 0.5, 2));
    repeat (tcnt)
    {
        var te = global.gfx_deb_i;
        global.gfx_deb_i = (te + 1) mod global.gfx_deb_max;
        var ta = random(360);
        if (thas_dir)
            ta = tdir + random_range(-65, 65);
        var tv = random_range(0.4, 1) * tspd;
        global.gfx_deb_t[te] = 1;
        global.gfx_deb_k[te] = tdk;
        global.gfx_deb_x[te] = tx + random_range(-3, 3);
        global.gfx_deb_y[te] = ty + random_range(-3, 3);
        global.gfx_deb_vx[te] = lengthdir_x(tv, ta);
        global.gfx_deb_vy[te] = lengthdir_y(tv, ta) - random(1.2);
        global.gfx_deb_ang[te] = random(360);
        global.gfx_deb_va[te] = random_range(-25, 25);
        global.gfx_deb_life[te] = tlife;
        global.gfx_deb_len[te] = random_range(1.5, 3);
        if (tdk == 1)
            global.gfx_deb_len[te] = random_range(2, 5);
    }
}
else if (tk == 5)
{
    var ts = global.gfx_shl_i;
    global.gfx_shl_i = (ts + 1) mod global.gfx_shl_max;
    global.gfx_shl_t[ts] = 1;
    global.gfx_shl_x[ts] = tx;
    global.gfx_shl_y[ts] = ty;
    global.gfx_shl_seed[ts] = irandom(9999);
}
