// DEADBOLT: Noir Remaster - combat VFX step (once per frame; oGfxEnv Step_0).
// Vanilla facts this relies on (decomp/CodeEntries):
//   fire_bullet bumps global.stat_bullets_fired once per bullet when team == "player" (fire_shotgun: once per pellet;
//   crossbow 18 and oSniperPlayer bump it by hand). Grenade launchers 28/33 and lich arm 29 never bump it.
//   Muzzle tip (shoot_default / rotate_arm): x + arm_xo * image_xscale + lengthdir_x(arm_l, arm_angle),
//                                            y + arm_yo * image_yscale + lengthdir_y(arm_l, arm_angle).
//   global.weapon[w, 3] == 1 = gun. Suppressed: 6 SUPP 9mm, 19 TACTICAL SMG, 25 SUPP PDW, 31 SUPP SHOTGUN.
//   Heavy: shotguns 2 SAWN-OFF, 13 COMBAT, 22 BLUNDERBUSS, 30 SEMI-AUTO; 15 REVENANT, 9 BOLT-ACTION RIFLE.
//   Melee (oP_Step_2 case 14): state 14 = swing; var1 is 0 on entry (shoot_pressed_default) and becomes 1 on the
//   strike frame. 32 SCYTHE (lunge hsp 32), 3 HAMMER, 20 SLEDGEHAMMER, 7 KNIFE, 27 LANDMINE (a plant, no swing),
//   default = 17 SICKLE, 4 unarmed punch, gun bash.
// Counters are tracked even when the remaster is off, so switching it on never fires stale bursts.
var cs_on = (global.gfx_on && global.gfx_vfx);
var cs_sh = global.stat_bullets_fired;
if (global.gfx_comb_shot_prev < 0 || cs_sh < global.gfx_comb_shot_prev)
    global.gfx_comb_shot_prev = cs_sh;
var cs_new = (cs_sh > global.gfx_comb_shot_prev);
global.gfx_comb_shot_prev = cs_sh;
var cs_i, cs_n, cs_a, cs_s;
// burst / ring / arc timers tick before new ones are set, so a fresh one is drawn for its full length
if (global.gfx_comb_mz_t > 0)
    global.gfx_comb_mz_t--;
if (global.gfx_comb_ring_t > 0)
    global.gfx_comb_ring_t--;
if (global.gfx_comb_sl_t > 0)
    global.gfx_comb_sl_t--;

// ---------- player: gun tip, new shot, melee strike ----------
var cs_got = 0;
var cs_gun = 0;
var cs_tx = 0;
var cs_ty = 0;
var cs_ta = 0;
var cs_w = 4;
var cs_st = -1;
var cs_v1 = 0;
var cs_px = 0;
var cs_py = 0;
var cs_xs = 1;
with (oP)
{
    if (!cs_got)
    {
        cs_got = 1;
        cs_w = weapon_current;
        cs_st = state;
        cs_v1 = var1;
        cs_xs = image_xscale;
        cs_px = x;
        cs_py = (bbox_top + bbox_bottom) / 2;
        if (visible && global.weapon[cs_w, 3] == 1)
        {
            cs_gun = 1;
            cs_ta = arm_angle;
            cs_tx = x + (arm_xo * image_xscale) + lengthdir_x(arm_l, arm_angle);
            cs_ty = y + (arm_yo * image_yscale) + lengthdir_y(arm_l, arm_angle);
        }
    }
}
var cs_strike = (cs_got && cs_st == 14 && cs_v1 >= 1 && global.gfx_comb_p_st == 14 && global.gfx_comb_p_v1 == 0);
global.gfx_comb_p_st = cs_st;
global.gfx_comb_p_v1 = cs_v1;

// ---------- muzzle burst + barrel heat ----------
if (cs_new && cs_gun && cs_w != 18 && cs_w != 29 && cs_w != 28 && cs_w != 33)
{
    var cs_k = 1;
    if (cs_w == 6 || cs_w == 19 || cs_w == 25 || cs_w == 31)
        cs_k = 0;
    else if (cs_w == 2 || cs_w == 13 || cs_w == 22 || cs_w == 30 || cs_w == 15 || cs_w == 9)
        cs_k = 2;
    // A shotgun bumps the counter once per pellet in the same frame: one burst per frame is the right answer.
    global.gfx_comb_heat = min(1, global.gfx_comb_heat + 0.07 + (0.07 * cs_k));
    if (cs_on)
    {
        global.gfx_comb_mz_t = 3;
        global.gfx_comb_mz_tm = 3;
        global.gfx_comb_mz_x = cs_tx;
        global.gfx_comb_mz_y = cs_ty;
        global.gfx_comb_mz_a = cs_ta;
        global.gfx_comb_mz_k = cs_k;
        global.gfx_comb_mz_pw = clamp(0.7 + (global.weapon[cs_w, 10] * 0.02), 0.7, 1.4);
        cs_n = 0;
        if (cs_k == 0)
            cs_n = irandom_range(2, 3);
        if (cs_k == 2)
        {
            cs_n = irandom_range(6, 8);
            global.gfx_comb_ring_t = global.gfx_comb_ring_tm;
        }
        for (cs_s = 0; cs_s < cs_n; cs_s++)
        {
            cs_i = global.gfx_comb_pt_i;
            global.gfx_comb_pt_i = (cs_i + 1) mod global.gfx_comb_pt_max;
            if (cs_k == 0)
            {
                cs_a = cs_ta + random_range(-35, 35);
                global.gfx_comb_pt_vx[cs_i] = lengthdir_x(random_range(1.5, 2.8), cs_a);
                global.gfx_comb_pt_vy[cs_i] = lengthdir_y(random_range(1.5, 2.8), cs_a);
                global.gfx_comb_pt_tm[cs_i] = irandom_range(4, 7);
                global.gfx_comb_pt_c[cs_i] = make_color_rgb(200, 225, 255);
            }
            else
            {
                cs_a = cs_ta + random_range(-26, 26);
                global.gfx_comb_pt_vx[cs_i] = lengthdir_x(random_range(2.5, 5), cs_a);
                global.gfx_comb_pt_vy[cs_i] = lengthdir_y(random_range(2.5, 5), cs_a);
                global.gfx_comb_pt_tm[cs_i] = irandom_range(10, 18);
                global.gfx_comb_pt_c[cs_i] = make_color_rgb(255, 150, 60);
            }
            global.gfx_comb_pt_x[cs_i] = cs_tx;
            global.gfx_comb_pt_y[cs_i] = cs_ty;
            global.gfx_comb_pt_t[cs_i] = global.gfx_comb_pt_tm[cs_i];
            global.gfx_comb_pt_k[cs_i] = 0;
        }
    }
}
global.gfx_comb_heat = max(0, global.gfx_comb_heat - (1 / (2.5 * room_speed)));
// warm barrel: thin curling wisps off the tip, denser the hotter it runs
if (global.gfx_comb_wisp_cd > 0)
    global.gfx_comb_wisp_cd--;
if (cs_on && cs_gun && global.gfx_comb_heat > 0.12 && global.gfx_comb_wisp_cd <= 0 && global.gfx_comb_mz_t <= 0)
{
    global.gfx_comb_wisp_cd = round(lerp(14, 4, global.gfx_comb_heat));
    cs_i = global.gfx_comb_pt_i;
    global.gfx_comb_pt_i = (cs_i + 1) mod global.gfx_comb_pt_max;
    global.gfx_comb_pt_x[cs_i] = cs_tx + random_range(-1, 1);
    global.gfx_comb_pt_y[cs_i] = cs_ty - 1;
    global.gfx_comb_pt_vx[cs_i] = random_range(-0.12, 0.12);
    global.gfx_comb_pt_vy[cs_i] = random_range(-0.45, -0.25);
    global.gfx_comb_pt_tm[cs_i] = irandom_range(34, 54);
    global.gfx_comb_pt_t[cs_i] = global.gfx_comb_pt_tm[cs_i];
    global.gfx_comb_pt_c[cs_i] = merge_colour(make_color_rgb(120, 124, 134), make_color_rgb(205, 200, 192), global.gfx_comb_heat);
    global.gfx_comb_pt_k[cs_i] = 2;
}

// ---------- melee slash arc ----------
if (cs_strike && cs_on && cs_w != 27)
{
    var cs_sk = 2;
    var cs_r = 15;
    var cs_cx = cs_px + (4 * cs_xs);
    if (cs_w == 32)
    {
        cs_sk = 0;
        cs_r = 34;
        cs_cx = cs_px + (16 * cs_xs);
    }
    else if (cs_w == 3 || cs_w == 20)
    {
        cs_sk = 1;
        cs_r = 20 + (4 * (cs_w == 20));
    }
    else if (cs_w == 4 || global.weapon[cs_w, 3] == 1)
        cs_r = 11;
    global.gfx_comb_sl_t = global.gfx_comb_sl_tm;
    global.gfx_comb_sl_x = cs_cx;
    global.gfx_comb_sl_y = cs_py;
    global.gfx_comb_sl_xs = cs_xs;
    global.gfx_comb_sl_k = cs_sk;
    global.gfx_comb_sl_r = cs_r;
    // scythe: lingering shadow embers along the blade path; hammer & the rest: spark burst at the strike end
    cs_n = 3;
    if (cs_sk == 0)
        cs_n = 7;
    if (cs_sk == 1)
        cs_n = 8;
    for (cs_s = 0; cs_s < cs_n; cs_s++)
    {
        cs_i = global.gfx_comb_pt_i;
        global.gfx_comb_pt_i = (cs_i + 1) mod global.gfx_comb_pt_max;
        if (cs_sk == 0)
        {
            cs_a = lerp(120, -40, random(1));
            if (cs_xs < 0)
                cs_a = 180 - cs_a;
            global.gfx_comb_pt_x[cs_i] = cs_cx + lengthdir_x(cs_r * random_range(0.75, 1), cs_a);
            global.gfx_comb_pt_y[cs_i] = cs_py + lengthdir_y(cs_r * random_range(0.75, 1), cs_a);
            global.gfx_comb_pt_vx[cs_i] = random_range(-0.3, 0.3) + (0.4 * cs_xs);
            global.gfx_comb_pt_vy[cs_i] = random_range(-0.5, -0.15);
            global.gfx_comb_pt_tm[cs_i] = irandom_range(22, 38);
            global.gfx_comb_pt_c[cs_i] = make_color_rgb(200, 24, 34);
            global.gfx_comb_pt_k[cs_i] = 1;
        }
        else
        {
            cs_a = -60;
            if (cs_sk == 2)
                cs_a = -30;
            if (cs_xs < 0)
                cs_a = 180 - cs_a;
            global.gfx_comb_pt_x[cs_i] = cs_cx + lengthdir_x(cs_r, cs_a);
            global.gfx_comb_pt_y[cs_i] = cs_py + lengthdir_y(cs_r, cs_a);
            cs_a += random_range(-60, 60);
            global.gfx_comb_pt_vx[cs_i] = lengthdir_x(random_range(1.5, 3.5), cs_a);
            global.gfx_comb_pt_vy[cs_i] = lengthdir_y(random_range(1.5, 3.5), cs_a) - 1;
            global.gfx_comb_pt_tm[cs_i] = irandom_range(6, 12);
            global.gfx_comb_pt_c[cs_i] = make_color_rgb(255, 205, 140);
            global.gfx_comb_pt_k[cs_i] = 0;
        }
        global.gfx_comb_pt_t[cs_i] = global.gfx_comb_pt_tm[cs_i];
    }
}

// ---------- particle motion ----------
for (cs_i = 0; cs_i < global.gfx_comb_pt_max; cs_i++)
{
    if (global.gfx_comb_pt_t[cs_i] > 0)
    {
        global.gfx_comb_pt_t[cs_i]--;
        cs_s = global.gfx_comb_pt_k[cs_i];
        if (cs_s == 0)
        {
            global.gfx_comb_pt_vx[cs_i] *= 0.93;
            global.gfx_comb_pt_vy[cs_i] += 0.12;
        }
        else if (cs_s == 1)
        {
            global.gfx_comb_pt_vx[cs_i] *= 0.95;
            global.gfx_comb_pt_vy[cs_i] -= 0.008;
        }
        else
        {
            // curl: a slow sideways sway that grows as the wisp rises and thins
            global.gfx_comb_pt_vx[cs_i] = (global.gfx_comb_pt_vx[cs_i] * 0.9) + (sin((global.gfx_comb_pt_t[cs_i] * 0.21) + cs_i) * 0.05);
            global.gfx_comb_pt_vy[cs_i] = max(global.gfx_comb_pt_vy[cs_i] - 0.006, -0.7);
        }
        global.gfx_comb_pt_x[cs_i] += global.gfx_comb_pt_vx[cs_i];
        global.gfx_comb_pt_y[cs_i] += global.gfx_comb_pt_vy[cs_i];
    }
}
