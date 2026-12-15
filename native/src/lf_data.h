/*
 * lf_data.h — 《午夜失物招領》核心資料定義（純 C，不依賴 Godot）
 *
 * 這裡定義「案件」的靜態內容：失物、線索、來客、結尾。
 * 故事內容都放在這裡，方便改劇本而不動邏輯。
 */
#ifndef LF_DATA_H
#define LF_DATA_H

#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

/* ---- 線索：物品上可被檢視發現的特徵 ---- */
typedef enum {
    LF_CLUE_HANDLE_COLOR = 0, /* 傘柄是藍色的（兩位來客都知道，不具鑑別力） */
    LF_CLUE_THREAD,           /* 傘骨上的白色細線（牙線） */
    LF_CLUE_NAME_STICKER,     /* 傘柄上的姓名貼 */
    LF_CLUE_COUNT
} lf_clue_t;

/* ---- 來客 ---- */
typedef enum {
    LF_VISITOR_A = 0, /* 聲稱：用牙線把骨架綁起來 */
    LF_VISITOR_B,     /* 聲稱：傘柄上有我貼的姓名貼 */
    LF_VISITOR_COUNT
} lf_visitor_t;

/* 線索的靜態定義 */
typedef struct {
    const char *id_text;      /* 線索 id（除錯用） */
    const char *examine_text; /* 玩家檢視時看到的描述 */
    bool present;             /* 這個特徵是否真的存在於物品上 */
} lf_clue_def_t;

/* 來客的靜態定義 */
typedef struct {
    const char *id_text;    /* 來客 id（除錯用） */
    const char *name;       /* 稱呼 */
    const char *claim_text; /* 來客聲稱的內容 */
    lf_clue_t claim_clue;   /* 這個聲稱對應哪條線索（用來判斷真偽） */
} lf_visitor_def_t;

/* 一個失物案件 */
typedef struct {
    const char *item_name;                       /* 失物名稱 */
    lf_clue_def_t clues[LF_CLUE_COUNT];          /* 所有線索 */
    lf_visitor_def_t visitors[LF_VISITOR_COUNT]; /* 所有來客 */
    lf_visitor_t correct_owner;                  /* 真正物主 */
    const char *correct_ending;                  /* 交對人的結尾 */
    const char *wrong_ending;                    /* 交錯人的結尾 */
} lf_case_def_t;

/* 取得「雨傘案」的定義 */
const lf_case_def_t *lf_case_umbrella(void);

#ifdef __cplusplus
}
#endif

#endif /* LF_DATA_H */