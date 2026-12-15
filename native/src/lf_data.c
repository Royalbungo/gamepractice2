/*
 * lf_data.c — 《午夜失物招領》案件資料（純 C）
 *
 * 雨傘案的劇本內容。改故事只需要改這裡。
 */
#include "lf_data.h"

/* ============ 第一案：紅色雨傘 ============ */
static const lf_case_def_t CASE_UMBRELLA = {
    .item_name = "紅色雨傘",

    .clues = {
        /* 0: 傘柄是藍色的（兩人都知道，不具鑑別力） */
        {
            .id_text = "handle_color",
            .examine_text = "傘柄是藍色的，漆面有些磨損。",
            .present = true,
        },
        /* 1: 傘骨上的白色細線（牙線）——真的存在 */
        {
            .id_text = "thread",
            .examine_text = "張開傘，傘骨接合處纏著一圈白色細線，像是有人仔細綁過。",
            .present = true,
        },
        /* 2: 傘柄上的姓名貼——不存在（有人說謊） */
        {
            .id_text = "name_sticker",
            .examine_text = "你把傘柄翻來覆去地看，上面空空蕩蕩，沒有任何姓名貼。",
            .present = false,
        },
    },

    .visitors = {
        /* A：聲稱用白線綁骨架 → 對應線索 thread（真的存在）→ 真物主 */
        {
            .id_text = "visitor_a",
            .name = "瘦高男人",
            .claim_text = "「我謹天在車站遺失了一把傘。那把傘……傘骨壞過，我用白線把骨架綁起來了。」",
            .claim_clue = LF_CLUE_THREAD,
        },
        /* B：聲稱有姓名貼 → 對應線索 name_sticker（不存在）→ 說謊 */
        {
            .id_text = "visitor_b",
            .name = "短髮女人",
            .claim_text = "「我來找我的傘。傘柄上有我貼的姓名貼，寫著我的名字。」",
            .claim_clue = LF_CLUE_NAME_STICKER,
        },
    },

    .correct_owner = LF_VISITOR_A,

    .correct_ending =
        "瘦高男人接過傘，指腹摩娑著那圈白線，小聲說："
        "「這把傘陪我走過最狼狽的那個雨季。修好它，我好像也把那天修好了。」",

    .wrong_ending =
        "短髮女人接過傘，翻來覆去地找她的姓名貼，怎麼也找不到。"
        "她抬頭看你，眼神裡沒有失而復得的喜悅，只有一片茫然。",
};

const lf_case_def_t *lf_case_umbrella(void) {
    return &CASE_UMBRELLA;
}