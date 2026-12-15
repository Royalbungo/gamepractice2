/*
 * test_umbrella.c — 雨傘案核心邏輯測試（純 C）
 *
 * 編譯：
 *   cc -std=c11 -Wall -Wextra -Isrc src/lf_data.c src/lf_game.c test/test_umbrella.c -o test_umbrella
 * 執行：
 *   ./test_umbrella
 */
#include "lf_game.h"
#include <stdio.h>
#include <assert.h>

static int passed = 0;
static int failed = 0;

#define CHECK(cond, msg)                          \
    do {                                          \
        if (cond) {                               \
            passed++;                             \
        } else {                                  \
            failed++;                             \
            printf("  ✗ FAIL: %s\n", msg);        \
        }                                         \
    } while (0)

int main(void) {
    const lf_case_def_t *c = lf_case_umbrella();

    printf("=== 雨傘案核心邏輯測試 ===\n\n");

    /* --- 案件定義正確性 --- */
    printf("[案件定義]\n");
    CHECK(c != NULL, "案件定義不可為 NULL");
    CHECK(c->item_name != NULL, "失物名稱不可為 NULL");
    CHECK(c->correct_owner == LF_VISITOR_A, "真正物主應為 A（牙線）");
    CHECK(c->correct_ending != NULL, "正確結局文字不可為 NULL");
    CHECK(c->wrong_ending != NULL, "錯誤結局文字不可為 NULL");

    /* 線索存在性：牙線存在、姓名貼不存在 */
    CHECK(c->clues[LF_CLUE_THREAD].present == true, "牙線線索應存在");
    CHECK(c->clues[LF_CLUE_NAME_STICKER].present == false, "姓名貼線索應不存在");
    CHECK(c->clues[LF_CLUE_HANDLE_COLOR].present == true, "傘柄顏色線索應存在");

    /* 來客聲稱對應的線索 */
    CHECK(c->visitors[LF_VISITOR_A].claim_clue == LF_CLUE_THREAD,
          "A 的聲稱應對應牙線線索");
    CHECK(c->visitors[LF_VISITOR_B].claim_clue == LF_CLUE_NAME_STICKER,
          "B 的聲稱應對應姓名貼線索");

    /* --- 遊戲流程 --- */
    printf("\n[遊戲流程]\n");
    lf_game_t g;
    lf_game_init(&g, c);

    CHECK(!lf_game_is_over(&g), "初始階段遊戲未結束");
    CHECK(g.phase == LF_PHASE_INVESTIGATE, "初始階段應為調查中");

    /* 檢視線索 */
    const char *txt = lf_game_examine(&g, LF_CLUE_THREAD);
    CHECK(txt != NULL, "檢視牙線線索應回傳文字");
    CHECK(g.clue_seen[LF_CLUE_THREAD] == true, "牙線線索應被標記為已檢視");
    CHECK(g.clue_seen[LF_CLUE_NAME_STICKER] == false, "姓名貼線索尚未檢視");

    /* 詢問來客 */
    txt = lf_game_ask(&g, LF_VISITOR_A);
    CHECK(txt != NULL, "詢問 A 應回傳文字");
    CHECK(g.visitor_asked[LF_VISITOR_A] == true, "A 應被標記為已詢問");

    /* 聲稱真偽判斷 */
    CHECK(lf_game_claim_is_true(&g, LF_VISITOR_A) == true,
          "A 的聲稱應為真（牙線存在）");
    CHECK(lf_game_claim_is_true(&g, LF_VISITOR_B) == false,
          "B 的聲稱應為假（姓名貼不存在）");

    /* 邊界測試：非法索引 */
    CHECK(lf_game_examine(&g, LF_CLUE_COUNT) == NULL, "非法線索索引應回傳 NULL");
    CHECK(lf_game_ask(&g, LF_VISITOR_COUNT) == NULL, "非法來客索引應回傳 NULL");

    /* --- 交還物品 --- */
    printf("\n[交還物品]\n");

    /* 交錯人（B）→ 錯誤結局 */
    lf_game_t g2;
    lf_game_init(&g2, c);
    const char *ending = lf_game_return(&g2, LF_VISITOR_B);
    CHECK(ending != NULL, "交還應回傳結局文字");
    CHECK(lf_game_is_over(&g2), "交還後遊戲應結束");
    CHECK(g2.handed_correct == false, "交給 B 應為交錯");
    CHECK(ending == c->wrong_ending, "交給 B 應為錯誤結局");

    /* 交對人（A）→ 正確結局 */
    lf_game_t g3;
    lf_game_init(&g3, c);
    ending = lf_game_return(&g3, LF_VISITOR_A);
    CHECK(ending != NULL, "交還應回傳結局文字");
    CHECK(g3.handed_correct == true, "交給 A 應為交對");
    CHECK(ending == c->correct_ending, "交給 A 應為正確結局");

    /* --- 結果 --- */
    printf("\n=== 測試結果：%d 通過，%d 失敗 ===\n", passed, failed);
    return failed == 0 ? 0 : 1;
}