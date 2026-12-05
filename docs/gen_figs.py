# -*- coding: utf-8 -*-
"""生成报告用图：架构图、流程图、三屏界面示意、数据恢复验证
输出目录：AccountBook/docs/figs
"""
import os
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch, FancyArrowPatch, Rectangle, FancyArrowPatch
from matplotlib import font_manager as fm

FONT = '/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc'
if os.path.exists(FONT):
    fm.fontManager.addfont(FONT)
plt.rcParams['font.sans-serif'] = ['Noto Sans CJK SC', 'Noto Sans CJK JP', 'Noto Sans CJK HK', 'WenQuanYi Zen Hei']
plt.rcParams['axes.unicode_minus'] = False

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'figs')
os.makedirs(OUT, exist_ok=True)


def box(ax, x, y, w, h, text, fc='#FFFFFF', ec='#3B6EF3', fs=10, bold=False, tc='#1F2329', lw=1.1, radius=0.03):
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle=f'round,pad=0,rounding_size={radius}',
                                fc=fc, ec=ec, lw=lw, zorder=3))
    ax.text(x + w / 2, y + h / 2, text, ha='center', va='center', fontsize=fs,
            color=tc, fontweight='bold' if bold else 'normal', zorder=4, linespacing=1.6)


def arrow(ax, x1, y1, x2, y2, color='#8A94A6', lw=1.1, style='-|>'):
    ax.add_patch(FancyArrowPatch((x1, y1), (x2, y2), arrowstyle=style, mutation_scale=9,
                                 color=color, lw=lw, zorder=2, shrinkA=2, shrinkB=2))


# ---------------- 图2.1 系统架构 ----------------
def draw_arch():
    fig, ax = plt.subplots(figsize=(7.4, 4.0), dpi=300)
    ax.set_xlim(0, 11.2); ax.set_ylim(0.55, 6.45); ax.axis('off')
    ax.add_patch(Rectangle((0, 0.55), 11.2, 5.9, fc='#FAFBFD', ec='none', zorder=0))

    for y, h, label, fc in [(4.85, 1.05, '表现层', '#EEF3FF'),
                            (3.0, 1.15, '业务层', '#EFF8F3'),
                            (1.25, 1.15, '数据层', '#FFF6E8')]:
        ax.add_patch(FancyBboxPatch((0.4, y), 10.45, h, boxstyle='round,pad=0,rounding_size=0.06',
                                    fc=fc, ec='#DCE1E8', lw=0.8, zorder=1))
        ax.text(0.66, y + h / 2, label, fontsize=10.5, color='#6E7B91', rotation=90,
                va='center', ha='center', zorder=2)

    # 表现层
    box(ax, 1.2, 4.98, 2.55, 0.78, 'Summary 收支汇总\n本月结余 / Canvas 饼图', fs=8.6)
    box(ax, 3.95, 4.98, 2.45, 0.78, 'AddRecord 记一笔\n新增 / 编辑 / 删除', fs=8.6)
    box(ax, 6.6, 4.98, 2.35, 0.78, 'RecordList 全部记录\n筛选 / 月份 / 列表', fs=8.6)
    box(ax, 9.15, 4.98, 1.55, 0.78, 'ArkUI\n@State / Router', fs=8.2, ec='#9DB2E8')

    # 业务层
    box(ax, 1.2, 3.2, 3.15, 0.8, 'RecordRepository（单例）\n增删改查 / 筛选 / 月度统计', ec='#22A06B', fs=8.6)
    box(ax, 4.55, 3.2, 2.1, 0.8, 'Record\n实体 + 序列化', ec='#22A06B', fs=8.4)
    box(ax, 6.85, 3.2, 1.95, 0.8, 'checkMoney\n金额边界校验', ec='#22A06B', fs=8.4)
    box(ax, 8.9, 3.2, 1.8, 0.8, 'DateUtil\n日期格式化', ec='#22A06B', fs=8.4)

    # 数据层
    box(ax, 1.2, 1.45, 3.0, 0.78, 'RecordStorage（接口）\nload() / save()', ec='#E8890C', fs=8.6)
    box(ax, 4.4, 1.45, 2.5, 0.78, 'PrefsRecordStorage\n懒加载 + flush', ec='#E8890C', fs=8.6)
    box(ax, 7.1, 1.45, 2.3, 0.78, 'Preferences\naccount_book_store', ec='#E8890C', fs=8.4)
    box(ax, 9.55, 1.45, 1.15, 0.78, 'FakeStorage\n（测试桩）', ec='#C9A227', fs=8.2, fc='#FFFDF2')

    arrow(ax, 2.45, 4.98, 2.45, 4.05)
    arrow(ax, 5.2, 4.98, 5.2, 4.05)
    arrow(ax, 7.7, 4.98, 7.7, 4.05)
    arrow(ax, 9.6, 4.98, 9.6, 4.05)

    arrow(ax, 4.35, 3.6, 4.55, 3.6, color='#B7BDC7', style='<|-|>')
    arrow(ax, 6.65, 3.6, 6.85, 3.6, color='#B7BDC7', style='<|-|>')
    arrow(ax, 8.8, 3.6, 8.9, 3.6, color='#B7BDC7', style='<|-|>')

    arrow(ax, 2.5, 3.2, 2.5, 2.23)
    arrow(ax, 5.6, 3.2, 5.6, 2.23)
    arrow(ax, 8.1, 3.2, 8.1, 2.23)
    arrow(ax, 3.0, 1.84, 4.4, 1.84, color='#B7BDC7')
    arrow(ax, 6.9, 1.84, 7.1, 1.84, color='#B7BDC7')
    ax.text(4.4, 1.24, '测试时用 FakeStorage 替换 PrefsRecordStorage 注入，业务代码零改动', fontsize=7, color='#A88612', zorder=4)

    ax.text(0.55, 6.18, '个人记账本系统架构（本人独立完成全部模块）', fontsize=8.2, color='#6E7B91')
    ax.text(9.25, 5.9, '橙线：仅测试时注入', fontsize=7, color='#C9A227')
    fig.tight_layout(pad=0.2)
    fig.savefig(os.path.join(OUT, 'fig_arch.png'), dpi=220, facecolor='#FAFBFD')
    plt.close(fig)


# ---------------- 图3.1 业务流程 ----------------
def draw_flow():
    fig, ax = plt.subplots(figsize=(5.4, 7.2), dpi=300)
    ax.set_xlim(0, 8.3); ax.set_ylim(0.35, 10.75); ax.axis('off')

    cx = 1.2
    steps = [
        (9.6, '首页点击「记一笔」\nrouter.pushUrl + id=-1'),
        (8.7, 'AddRecord 初始化\ntype=支出，日期=今天'),
        (7.8, '输入金额\n选择分类与日期'),
        (6.9, '点击保存\nonSave()'),
    ]
    for y, text in steps:
        box(ax, cx, y, 3.1, 0.72, text, fs=8.2)
    for y1 in [9.6, 8.7, 7.8, 6.9]:
        arrow(ax, cx + 1.55, y1, cx + 1.55, y1 - 0.18)

    box(ax, cx, 5.95, 3.1, 0.66, 'checkMoney 金额校验', fs=8.6, ec='#E8890C', fc='#FFF8EA')
    box(ax, 4.95, 5.92, 2.75, 0.72, 'AlertDialog 提示具体原因\n停留当前页，不写入数据', fs=7.8, ec='#E5484D', fc='#FEF2F2')
    arrow(ax, cx + 1.55, 6.9, cx + 1.55, 6.61)
    arrow(ax, cx + 3.1, 6.28, 4.95, 6.28, color='#E5484D')
    ax.text(4.0, 6.42, '不通过', fontsize=7, color='#E5484D', ha='center')

    down = [
        (5.05, '通过：生成 Record 对象\nid 由仓库分配'),
        (4.15, 'repo.add()\n写入内存数组'),
        (3.25, 'JSON.stringify 整表\nput 后 flush 落盘'),
        (2.35, 'Toast「记账成功」\nrouter.back()'),
        (1.45, '首页 onPageShow\n重算汇总、重绘饼图'),
    ]
    for i, (y, text) in enumerate(down):
        box(ax, cx, y, 3.1, 0.72, text, fs=8.2, ec='#22A06B')
    arrow(ax, cx + 1.55, 5.95, cx + 1.55, 5.77, color='#22A06B')
    for y in [5.05, 4.15, 3.25, 2.35]:
        arrow(ax, cx + 1.55, y, cx + 1.55, y - 0.18, color='#22A06B')

    box(ax, 4.95, 2.85, 2.75, 1.85,
        '读取链路\n\nloadAll() → storage.load()\n→ JSON.parse（失败降级 []）\n→ summary(month) 按分类累计\n→ Canvas 按占比画弧',
        fs=7.2, ec='#3B6EF3', fc='#F6F9FF')
    box(ax, 4.95, 1.35, 2.75, 1.25,
        '筛选链路\n\nRecordList 切换 全部/收入/支出\n与月份 → repo.query()\n→ 新数组替换 @State',
        fs=7.2, ec='#3B6EF3', fc='#F6F9FF')
    arrow(ax, 4.3, 1.85, 4.95, 1.9, color='#3B6EF3', style='-|>', lw=0.9)

    ax.text(0.3, 10.42, '记一笔 → 校验 → 落盘 → 汇总刷新 业务流程', fontsize=8.4, color='#6E7B91')
    fig.tight_layout(pad=0.1)
    fig.savefig(os.path.join(OUT, 'fig_flow.png'), dpi=220, facecolor='white')
    plt.close(fig)


# ---------------- 图6.1 三屏界面 ----------------
def draw_ui():
    fig, ax = plt.subplots(figsize=(7.2, 4.3), dpi=300)
    ax.set_xlim(0, 13.2); ax.set_ylim(0.15, 7.55); ax.axis('off')
    W, H = 3.5, 6.6

    def T(x, y, s, fs=4.6, color='#1F2329', ha='left', va='center', bold=False):
        ax.text(x, y, s, fontsize=fs, color=color, ha=ha, va=va, zorder=8,
                fontweight='bold' if bold else 'normal')

    def phone(x, y, title):
        ax.add_patch(FancyBboxPatch((x, y), W, H, boxstyle='round,pad=0,rounding_size=0.28',
                                    fc='#F3F4F8', ec='#C9CED6', lw=1.2, zorder=2))
        ax.add_patch(Rectangle((x + 0.42, y + 0.12), W - 0.84, 0.08, fc='#D9DEE7', ec='none', zorder=9))
        T(x + W / 2, y + H + 0.2, title, fs=9, color='#41464F', ha='center')

    def card(x, y, w, h, fc='#FFFFFF', radius=0.12):
        ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle=f'round,pad=0,rounding_size={radius}',
                                    fc=fc, ec='none', zorder=3))

    # ---- 屏1 汇总 ----
    x1, y1 = 0.3, 0.55
    phone(x1, y1, '① 收支汇总')
    T(x1 + 0.25, y1 + 6.12, '记账本', fs=10, bold=True)
    card(x1 + 2.3, y1 + 5.98, 1.0, 0.34, '#EEF3FF', 0.17)
    T(x1 + 2.8, y1 + 6.15, '2026-12', fs=5.2, color='#3B6EF3', ha='center')

    for i, (lab, val, color) in enumerate([('本月收入', '¥3000.00', '#22A06B'), ('本月支出', '¥1286.50', '#E5484D'), ('结余', '¥1713.50', '#22A06B')]):
        cx = x1 + 0.18 + i * 1.08
        card(cx, y1 + 5.1, 1.0, 0.72)
        T(cx + 0.5, y1 + 5.63, lab, fs=4.4, color='#6E7B91', ha='center')
        T(cx + 0.5, y1 + 5.32, val, fs=4.6, color=color, ha='center', bold=True)

    card(x1 + 0.18, y1 + 3.35, 3.14, 1.52)
    T(x1 + 0.35, y1 + 4.66, '支出分类占比', fs=4.8, color='#41464F')

    wedges = [(0.42, '#3B6EF3'), (0.25, '#E8890C'), (0.18, '#22A06B'), (0.15, '#8E5BD9')]
    start = 90
    for frac, color in wedges:
        ang = frac * 360
        ax.add_patch(matplotlib.patches.Wedge((x1 + 0.93, y1 + 4.02), 0.5, start - ang, start,
                                              width=0.2, fc=color, ec='white', lw=0.8, zorder=5))
        start -= ang
    T(x1 + 0.93, y1 + 4.06, '¥1286', fs=4.4, ha='center', bold=True)
    T(x1 + 0.93, y1 + 3.9, '总支出', fs=3.4, color='#9AA0A6', ha='center')

    for i, (name, pct, color) in enumerate([('餐饮', '42.0%', '#3B6EF3'), ('购物', '25.0%', '#E8890C'), ('交通', '18.0%', '#22A06B'), ('学习', '15.0%', '#8E5BD9')]):
        ly = y1 + 4.42 - i * 0.25
        ax.add_patch(Rectangle((x1 + 1.62, ly - 0.035), 0.1, 0.08, fc=color, ec='none', zorder=6))
        T(x1 + 1.78, ly, name, fs=4.2, color='#41464F')
        T(x1 + 3.1, ly, pct, fs=4.0, color='#6E7B91', ha='right')

    card(x1 + 0.18, y1 + 0.22, 1.48, 0.5, '#3B6EF3', 0.1)
    T(x1 + 0.92, y1 + 0.47, '记一笔', fs=4.8, color='white', ha='center')
    card(x1 + 1.8, y1 + 0.22, 1.48, 0.5, '#E9EEFB', 0.1)
    T(x1 + 2.54, y1 + 0.47, '全部记录', fs=4.8, color='#3B6EF3', ha='center')

    # ---- 屏2 记一笔 ----
    x2, y2 = 4.55, 0.55
    phone(x2, y2, '② 记一笔')
    T(x2 + 0.25, y2 + 6.12, '取消', fs=4.8, color='#6E7B91')
    T(x2 + W / 2, y2 + 6.12, '记一笔', fs=7.2, ha='center', bold=True)
    T(x2 + W - 0.25, y2 + 6.12, '保存', fs=4.8, color='#3B6EF3', ha='right')

    card(x2 + 0.22, y2 + 5.42, 1.45, 0.44, '#E5484D', 0.1)
    T(x2 + 0.945, y2 + 5.64, '支出', fs=4.8, color='white', ha='center')
    card(x2 + 1.78, y2 + 5.42, 1.45, 0.44)
    T(x2 + 2.505, y2 + 5.64, '收入', fs=4.8, color='#6E7B91', ha='center')

    T(x2 + 0.25, y2 + 5.18, '金额（元）', fs=4.2, color='#6E7B91')
    card(x2 + 0.22, y2 + 4.6, 3.0, 0.5)
    T(x2 + 0.4, y2 + 4.85, '32.50', fs=7, )

    T(x2 + 0.25, y2 + 4.38, '分类', fs=4.2, color='#6E7B91')
    for i, name in enumerate(['餐饮', '交通', '学习', '购物']):
        cx = x2 + 0.22 + i * 0.78
        card(cx, y2 + 3.9, 0.7, 0.34, '#3B6EF3' if i == 0 else '#FFFFFF', 0.16)
        T(cx + 0.35, y2 + 4.07, name, fs=4.4, color='white' if i == 0 else '#6E7B91', ha='center')

    T(x2 + 0.25, y2 + 3.68, '日期', fs=4.2, color='#6E7B91')
    card(x2 + 0.22, y2 + 3.1, 3.0, 0.44)
    T(x2 + 0.4, y2 + 3.32, '2026-12-05', fs=4.8)
    T(x2 + 3.05, y2 + 3.32, '选择', fs=4.2, color='#3B6EF3', ha='right')

    T(x2 + 0.25, y2 + 2.88, '备注（可选）', fs=4.2, color='#6E7B91')
    card(x2 + 0.22, y2 + 2.32, 3.0, 0.44)
    T(x2 + 0.4, y2 + 2.54, '食堂午饭', fs=4.8, color='#9AA0A6')

    T(x2 + 0.25, y2 + 2.08, '收入 / 支出切换后，分类候选同步切换', fs=3.6, color='#A8AFBA')

    card(x2 + 0.22, y2 + 1.3, 3.0, 0.44)
    T(x2 + 1.72, y2 + 1.52, '删除该记录（编辑态）', fs=4.6, color='#E5484D', ha='center')

    # ---- 屏3 全部记录 ----
    x3, y3 = 8.8, 0.55
    phone(x3, y3, '③ 全部记录')
    T(x3 + 0.25, y3 + 6.12, '返回', fs=4.8, color='#6E7B91')
    T(x3 + W / 2, y3 + 6.12, '全部记录', fs=7.0, ha='center', bold=True)
    T(x3 + W - 0.25, y3 + 6.12, '新增', fs=4.8, color='#3B6EF3', ha='right')

    for i, (name, active) in enumerate([('全部', True), ('收入', False), ('支出', False)]):
        cx = x3 + 0.22 + i * 0.6
        card(cx, y3 + 5.5, 0.55, 0.34, '#3B6EF3' if active else '#FFFFFF', 0.16)
        T(cx + 0.275, y3 + 5.67, name, fs=4.1, color='white' if active else '#6E7B91', ha='center')
    card(x3 + 2.35, y3 + 5.5, 0.88, 0.34, '#EEF3FF', 0.16)
    T(x3 + 2.79, y3 + 5.67, '全部月份', fs=3.7, color='#3B6EF3', ha='center')

    rows = [('餐饮', '支出', '-¥32.50', '2026-12-05  午饭', '#E5484D'),
            ('工资', '收入', '+¥3000.00', '2026-12-01', '#22A06B'),
            ('购物', '支出', '-¥128.00', '2026-12-03  日用品', '#E5484D'),
            ('交通', '支出', '-¥6.00', '2026-12-02  地铁', '#E5484D'),
            ('学习', '支出', '-¥59.00', '2026-12-01  参考书', '#E5484D')]
    for i, (cat, typ, amount, date, color) in enumerate(rows):
        ry = y3 + 4.72 - i * 0.74
        card(x3 + 0.22, ry, 3.0, 0.62)
        T(x3 + 0.38, ry + 0.45, cat, fs=5.0)
        T(x3 + 0.92, ry + 0.45, typ, fs=3.4, color=color)
        T(x3 + 3.06, ry + 0.45, amount, fs=4.6, color=color, ha='right')
        T(x3 + 0.38, ry + 0.17, date, fs=3.4, color='#9AA0A6')

    fig.tight_layout(pad=0.1)
    fig.savefig(os.path.join(OUT, 'fig_ui.png'), dpi=220, facecolor='white')
    plt.close(fig)


# ---------------- 图6.2 数据恢复 ----------------
def draw_restore():
    fig, ax = plt.subplots(figsize=(7.0, 3.2), dpi=300)
    ax.set_xlim(0, 11); ax.set_ylim(0, 4.9); ax.axis('off')

    steps = [(0.45, '① 录入 3 笔\n列表与汇总即时更新'), (2.75, '② 强制结束进程\n（任务管理器停应用）'),
             (5.05, '③ 重新启动\n进入 Summary 页'), (7.35, '④ Preferences 读取\nJSON 反序列化')]
    for x, t in steps:
        box(ax, x, 3.4, 2.0, 0.9, t, fs=7.6)
    arrow(ax, 2.45, 3.85, 2.75, 3.85)
    arrow(ax, 4.75, 3.85, 5.05, 3.85)
    arrow(ax, 7.05, 3.85, 7.35, 3.85)

    box(ax, 7.35, 1.55, 3.25, 1.45,
        '验证结果\n\n3 条记录完整恢复\n字段（类型/分类/金额/日期/备注）无丢失\n月度汇总与饼图与关闭前一致',
        fs=7.2, ec='#22A06B', fc='#F2FBF7')
    arrow(ax, 8.35, 3.4, 8.35, 3.0, color='#22A06B')

    # JSON 片段
    ax.add_patch(FancyBboxPatch((0.45, 0.45), 6.4, 2.45, boxstyle='round,pad=0,rounding_size=0.05',
                                fc='#F7F8FA', ec='#DCE1E8', lw=0.8, zorder=3))
    ax.text(0.7, 2.62, 'Preferences 中的存储内容（account_book_store / records_json）', fontsize=6.8, color='#6E7B91', zorder=4)
    code = ('[{"id":1,"type":"expend","category":"餐饮","money":32.5,\n'
            '  "date":"2026-12-05","remark":"午饭"},\n'
            ' {"id":2,"type":"income","category":"工资","money":3000,\n'
            '  "date":"2026-12-01","remark":""},\n'
            ' {"id":3,"type":"expend","category":"购物","money":128,\n'
            '  "date":"2026-12-03","remark":"日用品"}]')
    ax.text(0.7, 1.5, code, fontsize=6.2, color='#333A45', va='center', family='monospace', zorder=4, linespacing=1.6)

    ax.text(0.3, 4.62, '数据持久化与重启恢复验证', fontsize=8.2, color='#6E7B91')
    fig.tight_layout(pad=0.15)
    fig.savefig(os.path.join(OUT, 'fig_restore.png'), dpi=220, facecolor='white')
    plt.close(fig)


def trim_all():
    from PIL import Image, ImageChops
    for name in ['fig_arch.png', 'fig_flow.png', 'fig_ui.png', 'fig_restore.png']:
        path = os.path.join(OUT, name)
        im = Image.open(path).convert('RGB')
        bg = Image.new('RGB', im.size, (255, 255, 255))
        bbox = ImageChops.difference(im, bg).getbbox()
        pad = 24
        box = (max(0, bbox[0] - pad), max(0, bbox[1] - pad),
               min(im.width, bbox[2] + pad), min(im.height, bbox[3] + pad))
        im.crop(box).save(path)


if __name__ == '__main__':
    draw_arch()
    draw_flow()
    draw_ui()
    draw_restore()
    trim_all()
    print('figs ->', OUT)
