// DEADBOLT: Noir Remaster - combat VFX foreground draw (room space, over characters: oGfxEnvFx Draw_0 at depth -9995,
//). Barrel wisps, melee slash arcs, muzzle bursts, sparks, enemy aim glints.
// Enemy glint facts (decomp/CodeEntries, every pEnemy child calls init_ai -> init_default): alarm_ai alert 3 = has the
// player in sight, sets aiming = 1 and counts reaction (40..80 from first sight) down by 20 per tick, firing at <= 0;
// step_default turns aiming into state 8 (aim pose, rotate_arm) unless weapon_current == 4 (unarmed).
if (!global.gfx_on || !global.gfx_vfx)
    exit;
var cd_i, cd_f, cd_x, cd_y, cd_c, cd_a, cd_l, cd_s, cd_u, cd_w, cd_j, cd_n;

// ---------- barrel heat wisps + scythe shadow specks (normal blend) ----------
draw_set_blend_mode(bm_normal);
for (cd_i = 0; cd_i < global.gfx_comb_pt_max; cd_i++)
{
    if (global.gfx_comb_pt_t[cd_i] > 0 && global.gfx_comb_pt_k[cd_i] != 0)
    {
        cd_f = global.gfx_comb_pt_t[cd_i] / global.gfx_comb_pt_tm[cd_i];
        cd_x = global.gfx_comb_pt_x[cd_i];
        cd_y = global.gfx_comb_pt_y[cd_i];
        if (global.gfx_comb_pt_k[cd_i] == 2)
        {
            cd_u = 1 - cd_f;
            cd_c = global.gfx_comb_pt_c[cd_i];
            draw_set_alpha(0.3 * cd_f * min(1, cd_u * 5));
            draw_line_width_colour(cd_x, cd_y, cd_x - (global.gfx_comb_pt_vx[cd_i] * 6), cd_y - (global.gfx_comb_pt_vy[cd_i] * 6), 0.8 + (2 * cd_u), cd_c, cd_c);
        }
        else
        {
            draw_set_alpha(0.4 * cd_f);
            draw_circle_colour(cd_x, cd_y, 1.6, make_color_rgb(18, 8, 12), make_color_rgb(18, 8, 12), false);
        }
    }
}

// ---------- melee slash arc: tapered crescent strip, tail erodes as it fades ----------
if (global.gfx_comb_sl_t > 0)
{
    cd_f = global.gfx_comb_sl_t / global.gfx_comb_sl_tm;
    var cd_k = global.gfx_comb_sl_k;
    var cd_cx = global.gfx_comb_sl_x;
    var cd_cy = global.gfx_comb_sl_y;
    var cd_r = global.gfx_comb_sl_r;
    var cd_xs = global.gfx_comb_sl_xs;
    var cd_a0 = 50;
    var cd_a1 = -35;
    var cd_th = 3;
    if (cd_k == 0)
    {
        cd_a0 = 120;
        cd_a1 = -40;
        cd_th = 7;
    }
    else if (cd_k == 1)
    {
        cd_a0 = 110;
        cd_a1 = -60;
        cd_th = 5;
    }
    var cd_s0 = (1 - cd_f) * 0.55;
    // layers: 0 = noir shadow under the scythe (normal), 1 = glowing body (add), 2 = bright cutting edge (add)
    var cd_ly, cd_ox, cd_oy, cd_wm, cd_co, cd_al;
    for (cd_ly = 0; cd_ly < 3; cd_ly++)
    {
        cd_ox = 0;
        cd_oy = 0;
        cd_wm = 1;
        if (cd_ly == 0)
        {
            cd_ox = 2 * cd_xs;
            cd_oy = 2;
            cd_wm = 1.3;
            cd_co = make_color_rgb(16, 8, 12);
            cd_al = 0.35 * cd_f * (cd_k == 0);
            draw_set_blend_mode(bm_normal);
        }
        else if (cd_ly == 1)
        {
            cd_co = make_color_rgb(200, 210, 225);
            if (cd_k == 0)
                cd_co = make_color_rgb(150, 20, 30);
            else if (cd_k == 1)
                cd_co = make_color_rgb(255, 170, 90);
            cd_al = 0.75 * cd_f;
            draw_set_blend_mode(bm_add);
        }
        else
        {
            cd_wm = 0.3;
            cd_co = make_color_rgb(255, 255, 255);
            if (cd_k == 0)
                cd_co = make_color_rgb(230, 235, 245);
            else if (cd_k == 1)
                cd_co = make_color_rgb(255, 245, 225);
            cd_al = 0.9 * cd_f;
        }
        if (cd_al > 0)
        {
            draw_primitive_begin(pr_trianglestrip);
            for (cd_j = 0; cd_j <= 16; cd_j++)
            {
                cd_s = lerp(cd_s0, 1, cd_j / 16);
                cd_a = lerp(cd_a0, cd_a1, cd_s);
                if (cd_xs < 0)
                    cd_a = 180 - cd_a;
                // thin tail, full belly, needle-sharp head
                cd_w = max(0.6, cd_th * cd_wm * sin(cd_s * pi) * (0.4 + (0.6 * cd_s)));
                draw_vertex_colour(cd_cx + cd_ox + lengthdir_x(cd_r, cd_a), cd_cy + cd_oy + lengthdir_y(cd_r, cd_a), cd_co, cd_al * min(1, (cd_s - cd_s0) * 4));
                draw_vertex_colour(cd_cx + cd_ox + lengthdir_x(cd_r - cd_w, cd_a), cd_cy + cd_oy + lengthdir_y(cd_r - cd_w, cd_a), cd_co, 0);
            }
            draw_primitive_end();
        }
    }
}

// ---------- muzzle burst (add) ----------
draw_set_blend_mode(bm_add);
if (global.gfx_comb_mz_t > 0)
{
    cd_f = global.gfx_comb_mz_t / global.gfx_comb_mz_tm;
    cd_x = global.gfx_comb_mz_x;
    cd_y = global.gfx_comb_mz_y;
    cd_a = global.gfx_comb_mz_a;
    var cd_pw = global.gfx_comb_mz_pw;
    var cd_mk = global.gfx_comb_mz_k;
    var cd_px, cd_py, cd_tx, cd_ty, cd_hw;
    if (cd_mk == 0)
    {
        // suppressor: tight cool gas puff, no fireball
        var cd_cool = make_color_rgb(150, 190, 255);
        draw_set_alpha(0.5 * cd_f);
        draw_circle_colour(cd_x + lengthdir_x(3 + (2 * (1 - cd_f)), cd_a), cd_y + lengthdir_y(3 + (2 * (1 - cd_f)), cd_a), 2 + (2.5 * (1 - cd_f)), cd_cool, c_black, false);
        cd_px = lengthdir_x(1.3, cd_a + 90);
        cd_py = lengthdir_y(1.3, cd_a + 90);
        draw_set_alpha(0.7 * cd_f);
        draw_triangle_colour(cd_x + cd_px, cd_y + cd_py, cd_x - cd_px, cd_y - cd_py, cd_x + lengthdir_x(6, cd_a), cd_y + lengthdir_y(6, cd_a), make_color_rgb(225, 238, 255), make_color_rgb(225, 238, 255), c_black, false);
    }
    else if (cd_mk == 1)
    {
        // 3-lobe star: long forward lobe, two short swept lobes, side-port gas jets
        cd_l = (9 + (5 * cd_pw)) * (0.6 + (0.4 * cd_f));
        var cd_hot = make_color_rgb(255, 240, 200);
        var cd_amb = make_color_rgb(255, 160, 60);
        draw_set_alpha(0.85 * cd_f);
        for (cd_j = -1; cd_j <= 1; cd_j++)
        {
            cd_u = cd_a + (55 * cd_j);
            cd_hw = 2 * cd_pw;
            cd_s = cd_l;
            if (cd_j != 0)
            {
                cd_hw = 1.2;
                cd_s = cd_l * 0.45;
            }
            cd_px = lengthdir_x(cd_hw, cd_u + 90);
            cd_py = lengthdir_y(cd_hw, cd_u + 90);
            draw_triangle_colour(cd_x + cd_px, cd_y + cd_py, cd_x - cd_px, cd_y - cd_py, cd_x + lengthdir_x(cd_s, cd_u), cd_y + lengthdir_y(cd_s, cd_u), cd_hot, cd_hot, cd_amb, false);
        }
        cd_tx = cd_x - lengthdir_x(2, cd_a);
        cd_ty = cd_y - lengthdir_y(2, cd_a);
        draw_set_alpha(0.5 * cd_f);
        cd_s = 3 + (2 * (1 - cd_f));
        draw_line_width_colour(cd_tx, cd_ty, cd_tx + lengthdir_x(cd_s, cd_a + 90), cd_ty + lengthdir_y(cd_s, cd_a + 90), 1, make_color_rgb(210, 200, 180), c_black);
        draw_line_width_colour(cd_tx, cd_ty, cd_tx + lengthdir_x(cd_s, cd_a - 90), cd_ty + lengthdir_y(cd_s, cd_a - 90), 1, make_color_rgb(210, 200, 180), c_black);
        draw_set_alpha(cd_f);
        draw_circle_colour(cd_x, cd_y, 2, c_white, cd_hot, false);
    }
    else
    {
        // shotgun / magnum: wide jagged fiery cone
        var cd_fire0 = make_color_rgb(255, 220, 150);
        var cd_fire1 = make_color_rgb(170, 45, 0);
        draw_set_alpha(0.8 * cd_f);
        cd_px = lengthdir_x(2.5, cd_a + 90);
        cd_py = lengthdir_y(2.5, cd_a + 90);
        for (cd_j = -3; cd_j <= 3; cd_j++)
        {
            cd_u = cd_a + (7 * cd_j) + random_range(-2, 2);
            cd_s = (14 + (12 * cd_pw)) * random_range(0.55, 1) * (0.6 + (0.4 * cd_f)) * (1 - (abs(cd_j) * 0.08));
            draw_triangle_colour(cd_x + cd_px, cd_y + cd_py, cd_x - cd_px, cd_y - cd_py, cd_x + lengthdir_x(cd_s, cd_u), cd_y + lengthdir_y(cd_s, cd_u), cd_fire0, cd_fire0, cd_fire1, false);
        }
        draw_set_alpha(cd_f);
        draw_circle_colour(cd_x, cd_y, 4 * cd_pw, make_color_rgb(255, 235, 190), c_black, false);
    }
}
if (global.gfx_comb_ring_t > 0)
{
    // faint expanding shockwave ring just past the barrel (heavy weapons only)
    cd_f = global.gfx_comb_ring_t / global.gfx_comb_ring_tm;
    draw_set_alpha(0.3 * cd_f);
    draw_circle_colour(global.gfx_comb_mz_x + lengthdir_x(6, global.gfx_comb_mz_a), global.gfx_comb_mz_y + lengthdir_y(6, global.gfx_comb_mz_a), 4 + ((1 - cd_f) * 20 * global.gfx_comb_mz_pw), make_color_rgb(255, 210, 170), make_color_rgb(255, 210, 170), true);
}

// ---------- sparks / embers + scythe ember cores (add) ----------
for (cd_i = 0; cd_i < global.gfx_comb_pt_max; cd_i++)
{
    if (global.gfx_comb_pt_t[cd_i] > 0)
    {
        cd_n = global.gfx_comb_pt_k[cd_i];
        cd_f = global.gfx_comb_pt_t[cd_i] / global.gfx_comb_pt_tm[cd_i];
        cd_x = global.gfx_comb_pt_x[cd_i];
        cd_y = global.gfx_comb_pt_y[cd_i];
        cd_c = global.gfx_comb_pt_c[cd_i];
        if (cd_n == 0)
        {
            draw_set_alpha(cd_f);
            draw_line_width_colour(cd_x, cd_y, cd_x - (global.gfx_comb_pt_vx[cd_i] * 1.5), cd_y - (global.gfx_comb_pt_vy[cd_i] * 1.5), 1, cd_c, c_black);
        }
        else if (cd_n == 1)
        {
            draw_set_alpha(0.8 * cd_f);
            draw_circle_colour(cd_x, cd_y, 1, cd_c, c_black, false);
        }
    }
}

// ---------- enemy aim glints: restrained amber-crimson cross-star at the muzzle, brightening toward the shot ----------
var cd_tw = current_time * 0.012;
var cd_core = make_color_rgb(255, 235, 200);
var cd_arm = make_color_rgb(255, 140, 60);
var cd_halo = make_color_rgb(170, 40, 30);
var cd_gx, cd_gy, cd_ga, cd_gl;
with (pEnemy)
{
    if (hp > 0 && visible && alert == 3 && aiming && state == 8 && weapon_current != 4)
    {
        if (global.weapon[weapon_current, 3] == 1)
        {
            cd_w = 1 - clamp(reaction / 80, 0, 1);
            cd_gx = x + (arm_xo * image_xscale) + lengthdir_x(arm_l, arm_angle);
            cd_gy = y + (arm_yo * image_yscale) + lengthdir_y(arm_l, arm_angle);
            cd_ga = (0.35 + (0.55 * cd_w)) * (0.85 + (0.15 * sin(cd_tw + id)));
            cd_gl = 3 + (5 * cd_w);
            draw_set_alpha(cd_ga * 0.35);
            draw_circle_colour(cd_gx, cd_gy, 2 + (2 * cd_w), cd_halo, c_black, false);
            draw_set_alpha(cd_ga);
            draw_line_width_colour(cd_gx, cd_gy, cd_gx + (cd_gl * 1.4), cd_gy, 1, cd_arm, c_black);
            draw_line_width_colour(cd_gx, cd_gy, cd_gx - (cd_gl * 1.4), cd_gy, 1, cd_arm, c_black);
            draw_line_width_colour(cd_gx, cd_gy, cd_gx, cd_gy - cd_gl, 1, cd_arm, c_black);
            draw_line_width_colour(cd_gx, cd_gy, cd_gx, cd_gy + cd_gl, 1, cd_arm, c_black);
            draw_circle_colour(cd_gx, cd_gy, 1, cd_core, cd_arm, false);
        }
    }
}
draw_set_blend_mode(bm_normal);
draw_set_alpha(1);
