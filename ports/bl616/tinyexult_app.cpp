// TinyTang: TinyExult, the window that starts Ultima VII.
//
// Unlike TinyNES, TinyGBC, TinySNES and TinyGBA this app has no library and no
// pages: Exult is one program with one set of game data already on the card, so
// the window opens and starts it, and the only controls are for the case where
// the install is incomplete.  The core load and the AE350 run are the same
// in-process path TinyCreature uses, and the desktop core comes back on every
// completed run.
//
// Exult asks for its game data with the runtime's FILE requests as it needs it,
// so this passes no data file: tang_ae350_run's second argument is for the
// one-file WANT protocol the console cores use.

#include <stdio.h>
#include <stdint.h>
#include <string.h>

extern "C" {
#include "ff.h"
#include "td_apps.h"
#include "tinydesk/td.h"
#include "tang_ae350_run.h"
#include "tang_core_load.h"
#include "tang_fpga_link.h"

int tdsh_printf(const char *fmt, ...);
}

#include "FreeRTOS.h"
#include "task.h"

namespace {

constexpr char CORE_REAL[] = "/sd/root/cores/console138k/tinyexult.bin";
constexpr char PLAYER_REAL[] = "/sd/root/ae350/tinyexult-play.elf";
constexpr char DESKTOP_REAL[] = "/sd/root/cores/console138k/tinytang.bin";
/* The rate this image's AE350 UART is built for (ae350_sys.sv, UART_DIV2 30),
 * and the rate tools/tang_up.sh leaves the link at. */
constexpr uint32_t EXULT_BAUD = 5000000;
/* Reported in the window when the machine never came up, as against the
 * program's own exit code. */
constexpr int START_FAILED = -1;

constexpr int WIN_W = 52;
constexpr int WIN_H = 12;
constexpr uint32_t TICK_MS = 400;
constexpr uint32_t LAUNCH_STACK_WORDS = 2048;

td_window_t *s_win;
td_widget_t *s_core_line;
td_widget_t *s_player_line;
td_widget_t *s_status;
td_widget_t *s_retry;
bool s_launching;
bool s_finished;
int s_last_code;

void say(const char *text)
{
    if (s_status != nullptr && strcmp(td_widget_text(s_status), text) != 0) {
        td_widget_set_text(s_status, text);
    }
}

bool installed(const char *path)
{
    FILINFO info;
    return f_stat(path, &info) == FR_OK && (info.fattrib & AM_DIR) == 0 &&
           info.fsize != 0;
}

/* Say what is on the card, and report whether the game can start. */
bool refresh_install(void)
{
    const bool core = installed(CORE_REAL);
    const bool player = installed(PLAYER_REAL);
    if (s_core_line != nullptr) {
        td_widget_set_text(s_core_line, core ? "Core:    installed" : "Core:    missing");
    }
    if (s_player_line != nullptr) {
        td_widget_set_text(s_player_line,
                           player ? "Player:  installed" : "Player:  missing");
    }
    if (!core) {
        say("The TinyExult core is not on the card.");
    } else if (!player) {
        say("TinyExult's program is not on the card.");
    }
    return core && player;
}

void launch_task(void *)
{
    const tang_load_result_t loaded = tang_core_load(CORE_REAL);
    int code = 1;
    if (loaded == TANG_LOAD_OK) {
        /* Unlike the console cores, this image holds the A25 in reset behind a
         * DDR3 controller test until a host trains it and hands the controller
         * over (tools/tang_up.sh does that from a PC).  Without it the boot ROM
         * never answers and tang_ae350_run gives up in a few seconds. */
        if (tang_ae350_ddr3_up(EXULT_BAUD) != 0) {
            /* A distinct code, so the window can say this was the DDR3
             * bring-up and not the program: both used to report 1. */
            (void)tang_core_load(DESKTOP_REAL);
            s_last_code = START_FAILED;
            s_finished = true;
            s_launching = false;
            vTaskDelete(nullptr);
            return;
        }
        /* Exult takes the card's game data through FILE requests and ends when
         * the player quits from its own menu; tang_ae350_run follows its output
         * until then.  No data file: that argument is the console cores'
         * one-file WANT protocol. */
        code = tang_ae350_run(PLAYER_REAL, nullptr);
        /* Put the desktop back whatever Exult reported, so a failed start
         * cannot leave an empty machine on the screen. */
        (void)tang_core_load(DESKTOP_REAL);
    } else if (loaded == TANG_LOAD_BUSY) {
        tdsh_printf("tinyexult: another core load is already running\r\n");
    } else {
        tdsh_printf("tinyexult: the core did not load\r\n");
    }
    tdsh_printf("tinyexult: done (%d), %u bytes of stack left\r\n", code,
                (unsigned)(uxTaskGetStackHighWaterMark(nullptr) * sizeof(StackType_t)));
    s_last_code = code;
    s_finished = true;
    s_launching = false;
    vTaskDelete(nullptr);
}

/* Start the game.  Returns false when it could not even be started, having
 * said why. */
bool start(void)
{
    if (s_launching) {
        say("TinyExult is already starting");
        return true;
    }
    if (!refresh_install()) {
        return false;
    }
    s_finished = false;
    s_launching = true;
    say("Starting Ultima VII ...");
    if (xTaskCreate(launch_task, "exlaunch", LAUNCH_STACK_WORDS, nullptr,
                    tskIDLE_PRIORITY + 1, nullptr) != pdPASS) {
        s_launching = false;
        say("Not enough memory to start TinyExult.");
        return false;
    }
    return true;
}

/* Only offered once a start has failed, so the window never sits on a dead
 * install with no way forward. */
void on_retry(td_widget_t *, void *)
{
    if (s_launching) {
        return;
    }
    s_finished = false;
    if (!start() && s_retry != nullptr) {
        td_widget_set_visible(s_retry, true);
    }
}

void on_close(td_window_t *)
{
    s_win = nullptr;
    s_core_line = nullptr;
    s_player_line = nullptr;
    s_status = nullptr;
    s_retry = nullptr;
    /* Closing the window while a start is in flight is not a cancel: the task
     * owns the core until it ends, and it restores the desktop itself.  The
     * flag is left alone so re-opening does not start a second one. */
}

void on_tick(td_window_t *)
{
    if (!s_finished || s_launching) {
        return;
    }
    s_finished = false;
    (void)refresh_install();
    if (s_last_code == START_FAILED) {
        say("The board did not start: see the shell log.");
    } else {
        char text[64];
        snprintf(text, sizeof text, "Returned to TinyDesk (%d).", s_last_code);
        say(text);
    }
    if (s_retry != nullptr) {
        td_widget_set_visible(s_retry, true);
    }
}

void launch(void)
{
    if (s_win != nullptr && td_win_is_open(s_win)) {
        td_win_focus(s_win);
        return;
    }

    td_window_desc_t desc = {};
    desc.title = "TinyExult";
    desc.rect = td_rect(-1, -1, WIN_W, WIN_H);
    desc.flags = TD_WIN_MOVABLE | TD_WIN_CLOSABLE;
    desc.min_w = WIN_W;
    desc.min_h = WIN_H;
    desc.on_close = on_close;
    desc.on_tick = on_tick;
    desc.tick_ms = TICK_MS;
    desc.icon = "U7";
    s_win = td_win_create(&desc);
    if (s_win == nullptr) {
        return;
    }

    td_label(s_win, 1, 1, 0, "Ultima VII: The Black Gate");
    s_core_line = td_label(s_win, 1, 3, 0, "");
    s_player_line = td_label(s_win, 1, 4, 0, "");
    s_retry = td_button(s_win, 1, 7, "Start", on_retry, nullptr);
    td_widget_set_visible(s_retry, false);
    s_status = td_label(s_win, 1, 9, 0, "");
    td_widget_set_color(s_status, td_theme()->dim, TD_COLOR_DEFAULT);

    /* No launcher: opening the window is the start, every time it is opened.
     * A game that has ended is started again the same way; only an incomplete
     * install stops it, and then the Start button is the way to try. */
    if (s_launching) {
        say("TinyExult is running.");
    } else if (!start() && s_retry != nullptr) {
        td_widget_set_visible(s_retry, true);
    }
}

const td_app_t s_app = {"TinyExult", launch, "U7"};

} // namespace

extern "C" void td_tinyexult_register(void)
{
    (void)td_app_register(&s_app);
}
