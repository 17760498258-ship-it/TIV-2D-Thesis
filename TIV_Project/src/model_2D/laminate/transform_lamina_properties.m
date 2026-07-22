%% transform_lamina_properties.m — 单层板属性坐标变换
%  提取自: laminate_CLT_v22.m
%  将材料属性从材料坐标系 (1,2) 变换到层合板坐标系 (x,y)

function lamina_xy = transform_lamina_properties(E1, E2, G12, nu12, alpha1, alpha2, theta_deg)
% transform_lamina_properties — 单层材料属性旋转变换
%
% 输入:
%   E1, E2    — 纵向/横向弹性模量 (Pa)
%   G12        — 面内剪切模量 (Pa)
%   nu12       — 主泊松比
%   alpha1, alpha2 — 纵向/横向热膨胀系数 (/K)
%   theta_deg  — 纤维角度 (°)
%
% 输出 lamina_xy 结构体 (在层合板 x-y 坐标系):
%   .Qbar      — 变换后的缩减刚度矩阵 (3×3)
%   .alpha_xy  — 变换后的 CTE 向量 [αx; αy; αxy_eng]
%   .Sbar      — 变换后的柔度矩阵 (3×3)
%   .Ex, .Ey   — x/y 方向等效弹性模量 (Pa)
%   .Gxy       — 面内剪切模量 (Pa)
%   .nuxy      — 等效泊松比

theta = theta_deg * pi / 180;
c = cos(theta); s = sin(theta);

%% ── 材料坐标系缩减刚度矩阵 Q (平面应力) ─────────────────────────────
nu21 = nu12 * E2 / E1;
denom = 1 - nu12 * nu21;

Q11 = E1 / denom;
Q22 = E2 / denom;
Q12 = nu12 * E2 / denom;
Q66 = G12;

Q = [Q11, Q12,    0;
     Q12, Q22,    0;
       0,   0, Q66];

%% ── 旋转变换矩阵 T ───────────────────────────────────────────────────
%  σ_12 = T · σ_xy (应力变换)
T = [ c^2,  s^2,  2*c*s;
      s^2,  c^2, -2*c*s;
     -c*s, c*s,  c^2 - s^2];

%  ε_12 = T^(-T) · ε_xy (应变变换)
T_inv_T = [ c^2,  s^2,  c*s;
            s^2,  c^2, -c*s;
          -2*c*s, 2*c*s, c^2 - s^2];

%% ── 变换后的刚度矩阵: Qbar = T^(-1) · Q · T^(-T) ─────────────────────
Qbar = T \ (Q * T_inv_T);

%% ── 热膨胀系数变换 ──────────────────────────────────────────────────
%  α_12 = T_CTE · α_xy,  其中 T_CTE 使用工程剪应变约定
alpha_vec_12 = [alpha1; alpha2; 0];   % 材料坐标系
alpha_vec_xy = T_inv_T' \ alpha_vec_12;  % 反变换
% 注意: αxy 是工程剪应变分量 (×2 修正)
alpha_xy_eng = [alpha_vec_xy(1); alpha_vec_xy(2); 2 * alpha_vec_xy(3)];

%% ── 等效工程常数 ────────────────────────────────────────────────────
Sbar = inv(Qbar);
Ex   = 1 / Sbar(1, 1);
Ey   = 1 / Sbar(2, 2);
Gxy  = 1 / Sbar(3, 3);
nuxy = -Sbar(1, 2) * Ex;

%% ── 打包输出 ────────────────────────────────────────────────────────
lamina_xy = struct();
lamina_xy.Qbar     = Qbar;
lamina_xy.Sbar     = Sbar;
lamina_xy.alpha_xy = alpha_xy_eng;
lamina_xy.Ex       = Ex;
lamina_xy.Ey       = Ey;
lamina_xy.Gxy      = Gxy;
lamina_xy.nuxy     = nuxy;
lamina_xy.theta    = theta;
end
