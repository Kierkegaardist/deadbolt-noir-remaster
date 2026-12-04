// oGfxPost Create_0: Persistent post-processing & Remaster UI controller.
// Runs at depth -100001 (Draw_73) over the finished application surface.
sprite_index = -1;
persistent = true;
s_half = -1;
q_a = -1;
q_b = -1;
e_a = -1;
e_b = -1;
s_full = -1;
s_streak = -1;
s_orig = -1;
s_edge = -1;
s_noise = -1;
post_aw = -1;
post_ah = -1;
note_t = 0;
note_msg = "";
// Eased grading parameters
g_tr = 1; g_tg = 0.96; g_tb = 0.90;
g_lr = 0.01; g_lg = 0.014; g_lb = 0.032;
g_k = 0.22;
g_vig = 0.32;
g_b1 = 0.55;
g_b2 = 0.32;
g_br = 1; g_bg = 0.94; g_bb = 0.84;
g_st = 0.28;
g_sr = 0.80; g_sg = 0.88; g_sb = 1.0;
g_desat = 0;
g_noir = 0;
post_spd = 0;
post_seed = 0;
// Menu state ([F10] Remaster Settings overlay)
menu_open = 0;
menu_sel = 0;
