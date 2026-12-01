cmake_minimum_required(VERSION 3.15)

# Diagnostic: drop the newlib/stdio port without touching anything else.
if(DEFINED ENV{TINYTANG_MIN})
    include(proj.min.conf)
elseif(DEFINED ENV{TINYTANG_RTOS})
    include(proj.rtos.conf)
elseif(DEFINED ENV{TINYTANG_NONEWLIB})
    include(proj.nonewlib.conf)
else()
    include(proj.conf)
endif()

find_package(bouffalo_sdk REQUIRED HINTS $ENV{BL_SDK_BASE})

sdk_add_include_directories(. ports/bl616 third_party/tinydesk-shell/include)

# TinyDesk Shell's core is C11 (it uses max_align_t) while the SDK compiles C
# as gnu99, so raise the standard.  Phosphor also uses C++17 aggregate
# initialisation, which the SDK otherwise compiles as C++11, so the two
# languages are given their flags separately.
sdk_add_compile_options($<$<COMPILE_LANGUAGE:C>:-std=gnu11>
                        $<$<COMPILE_LANGUAGE:CXX>:-std=gnu++17>)

# Diagnostic: build without the scheduler and shell, to isolate the USB
# bring-up from everything above it.  Selected by the environment so it does
# not disturb the SDK's own CMake definitions.
if(DEFINED ENV{TINYTANG_USB_ONLY})
    sdk_add_compile_definitions(-DTINYTANG_USB_ONLY=1)
endif()

if(DEFINED ENV{TINYTANG_REF} OR DEFINED ENV{TINYTANG_RTOS})
    # Reference build: the SDK's own device CDC example, unmodified, compiled
    # in this project with this proj.conf.  It answers whether the failure is
    # in our USB code or in the project configuration, because nothing else
    # differs.
    target_sources(app PRIVATE ref/cdc_acm_template.c)
    if(DEFINED ENV{TINYTANG_RTOS})
        sdk_set_main_file(ref/ref_rtos_main.c)
    else()
        sdk_set_main_file(ref/ref_main.c)
    endif()
else()
    # Our code only.  TinyDesk Shell is consumed as the
    # third_party/tinydesk-shell submodule: carried patches are applied before
    # compiling its portable core; its include tree is on the path, and its
    # platform API, filesystem and console are implemented under ports/bl616.
    execute_process(
        COMMAND bash "${CMAKE_CURRENT_SOURCE_DIR}/scripts/apply-tdsh-patches.sh"
        RESULT_VARIABLE TINYTANG_TDSH_PATCH_RESULT)
    if(NOT TINYTANG_TDSH_PATCH_RESULT EQUAL 0)
        message(FATAL_ERROR "TinyDesk Shell patches could not be applied")
    endif()
    # The same for third_party/tinydesk: a cartridge is not text, and the
    # slider widget the console apps' Audio pages use.
    execute_process(
        COMMAND bash "${CMAKE_CURRENT_SOURCE_DIR}/scripts/apply-tinydesk-patches.sh"
        RESULT_VARIABLE TINYTANG_TINYDESK_PATCH_RESULT)
    if(NOT TINYTANG_TINYDESK_PATCH_RESULT EQUAL 0)
        message(FATAL_ERROR "TinyDesk patches could not be applied")
    endif()

    # These public limits change tdsh_session_t's layout.  The shell, desktop,
    # bridge and every C/C++ port source must use the same definitions.
    # 48 entries of 1 + 32 + 128 bytes cost 7728 bytes per session, versus
    # 18496 upstream.  Keep the established 16 KB worker stack (BL6-009).
    sdk_add_compile_definitions(
        -DTDSH_MAX_VARS=48 -DTDSH_VAR_NAME_MAX=32
        -DTDSH_VAR_VALUE_MAX=128 -DTDSH_SCRIPT_TASK_STACK=16384)

    file(GLOB TINYTANG_SOURCES "ports/bl616/*.c")

    # Tang-Phosphor's host side, ported from Tang-Control as C++ and kept close
    # to it: the extended-protocol transport and the `phosphor` command.
    file(GLOB TINYTANG_PHOSPHOR_SOURCES "ports/bl616/phosphor/*.cpp")
    target_include_directories(app PRIVATE ports/bl616/phosphor)
    file(GLOB TDSH_CORE_SOURCES "third_party/tinydesk-shell/src/core/*.c")

    # TinyDesk, the desktop environment, at v0.5.2.  Its core and apps are
    # compiled here against third_party/tinydesk-shell; TinyDesk 0.5 also
    # carries a nested shell checkout (its third_party/tdsh), which this build
    # never compiles, so there is still one shell in the image.  The filesystem
    # comes from its own ports/common/td_fs_stdio.c, which is written against
    # stdio, <dirent.h> and <sys/stat.h> and therefore lands on this port's
    # FatFS shim unmodified.
    #
    # The geometry is the output of TD_MAX_COLS x TD_MAX_ROWS x 8 bytes, two
    # buffers: 100x30 costs about 48 KB for the screens and 25 KB for the
    # terminal view, against the BL616's 320 KB of OCRAM.
    file(GLOB TINYDESK_CORE_SOURCES "third_party/tinydesk/src/*.c")

    # Only the local apps.  TinyDesk's own apps/apps.c registers Network,
    # MQTT, Modbus and the OTA updater as well, and those sit on
    # proto/td_sock.c and proto/td_tls.c -- POSIX sockets, esp_timer, and
    # mbedTLS with esp_crt_bundle.  None of that exists on the BL616, so
    # apps.c, mqtt.c, modbus.c, network.c and update.c stay out and this port
    # supplies td_apps_register_all() itself.  desktop.c is the window
    # manager's own app; the rest are local and use the card.
    set(TINYDESK_APP_SOURCES
        third_party/tinydesk/apps/about.c
        third_party/tinydesk/apps/counter.c
        third_party/tinydesk/apps/datetime.c
        third_party/tinydesk/apps/desktop.c
        third_party/tinydesk/apps/editor.c
        third_party/tinydesk/apps/files.c
        third_party/tinydesk/apps/logview.c
        third_party/tinydesk/apps/session.c
        third_party/tinydesk/apps/settings.c
        third_party/tinydesk/apps/sysmon.c
        third_party/tinydesk/apps/taskmgr.c
        third_party/tinydesk/apps/terminal.c
        # TinyDesk 0.5: the Image Viewer and the Recycle Bin are registered by
        # this port; the rest are what 0.5's desktop, Files, Editor and session
        # call into (shortcuts, the bin, the on-screen keyboard, sign-in, kiosk,
        # picture files, the Editor's Python lexer, and pyui's detach hook, which
        # has nothing to detach on a board without Python).
        third_party/tinydesk/apps/imageview.c
        third_party/tinydesk/apps/imagefile.c
        third_party/tinydesk/apps/trash.c
        third_party/tinydesk/apps/shortcut.c
        third_party/tinydesk/apps/osk.c
        third_party/tinydesk/apps/login.c
        third_party/tinydesk/apps/kiosk.c
        third_party/tinydesk/apps/editor_py.c
        third_party/tinydesk/apps/pyui.c)
    sdk_add_include_directories(
        third_party/tinydesk/include
        third_party/tinydesk/apps
        third_party/tinydesk/ports/common)
    # The terminal scrollback and the widget pool are the two pooled
    # allocations this port can size down without touching the display grid or
    # the vendored library: 12 rows of scrollback cost 3,840 bytes per terminal
    # and there are two, and the widget pool is 148 bytes a slot.  Four rows is
    # the floor that keeps the scrollback array non-empty, and 64 widgets is the
    # budget the open windows share -- a window refused slots opens with
    # incomplete set rather than crashing (td_widgets.h).
    sdk_add_compile_definitions(
        -DTD_MAX_COLS=80 -DTD_MAX_ROWS=45
        -DTD_VT_SCROLLBACK=4 -DTD_MAX_WIDGETS=64
        -DTD_SCREENS=1 -DTD_TERMINAL_KEEP_SCREEN=0)
    # One terminal (the desk layer; no second screen) and the Terminal app's
    # screen only while a window shows it -- TinyDesk patches 0005 and 0006,
    # together about 20 KB of RAM.
    # This port registers twenty-four apps since the Reader (TinyDesk 0.5's Image
    # Viewer and Recycle Bin, the port's console apps and readers), and
    # TinyDesk's registry answers -1 past its size, silently: an app registered
    # last would never reach the start menu.  Twenty-eight leaves room and costs
    # a pointer each (td_wm.h, td_app_register).
    sdk_add_compile_definitions(-DTD_MAX_APPS=28)
    # The Editor allocates its whole buffer and undo history when it opens,
    # about 25 KB at the defaults (16 KB + 8.7 KB).  8 KB files and 2 KB of
    # undo text halve that; larger files open read-only (TDESK-016).
    sdk_add_compile_definitions(-DTD_EDITOR_MAX=8192 -DTD_EDITOR_UNDO=2048)

    # The shell prints with printf; with CONFIG_NEWLIB off that resolves to the
    # SDK's UART printf.  Redirect only the shell's translation units to this
    # port's console implementation (see tdsh_stdio_redirect.h).
    set_source_files_properties(${TDSH_CORE_SOURCES} PROPERTIES
        COMPILE_OPTIONS "-include;${CMAKE_CURRENT_SOURCE_DIR}/ports/bl616/tdsh_stdio_redirect.h")

    target_sources(app PRIVATE ${TINYTANG_SOURCES} ${TINYTANG_PHOSPHOR_SOURCES}
                               # TinyNES: the library browser and the settings,
                               # one window with a tab each.
                               ports/bl616/tinynes_app.cpp
                               # TinyGBC: the cartridge library and its core.
                               ports/bl616/tinygbc_app.cpp
                               # TinySNES: the cartridge library; the BL616 streams the ROM.
                               ports/bl616/tinysnes_app.cpp
                               # TinyGBA: the cartridge library, page one.
                               ports/bl616/tinygba_app.cpp
                               # TinyExult: one fixed game, so no library and
                               # no pages -- the window opens and starts it.
                               ports/bl616/tinyexult_app.cpp
                               ports/bl616/tinyreader_app.cpp
                               ports/bl616/tiny89_app.cpp
                               # TinyCreature: its fixed Celtic scene launcher.
                               ports/bl616/tinycreature_app.cpp
                               ports/bl616/tinynode_app.cpp
                               # The pack plumbing both readers share: discovery,
                               # metadata, index records and the title search.
                               ports/bl616/td_pack.c
                               # TinyWiki: an offline encyclopedia pack, built
                               # from a Kiwix archive by tools/make_wiki_pack.py.
                               ports/bl616/td_wiki_app.cpp
                               # TinyGutenberg: books on the card, chaptered and
                               # resumed, from a Gutenberg archive.
                               ports/bl616/td_gutenberg_app.cpp
                               # The USB-A I2C bus client and `tangi2c` command.
                               ports/bl616/tang_i2c.cpp
                               ${TDSH_CORE_SOURCES}
                               ${TINYDESK_CORE_SOURCES} ${TINYDESK_APP_SOURCES}
                               third_party/tinydesk/ports/common/td_fs_stdio.c)
    sdk_set_main_file(main.cpp)

    # The crash recorder takes over the SDK's exception handler, which would
    # otherwise print to an unconnected UART and spin, and the Bluetooth
    # controller library's fatal-error exit, which would jump to address 0
    # (ports/bl616/tang_crash.h).  Upstream's allocator already returns NULL on
    # failure, so its wrappers only record the refused request rather than
    # replace the allocation (ports/bl616/tang_heap.h).  None is weak, so the
    # linker renames them.
    sdk_add_link_options(-Wl,--wrap=exception_entry -Wl,--wrap=platform_reset)
    sdk_add_link_options(-Wl,--wrap=kmalloc -Wl,--wrap=krealloc)
    # FreeRTOS's pvPortMalloc takes OCRAM only; the wrapper lets task stacks
    # fall back to the WRAM heap (ports/bl616/tang_heap.c).
    sdk_add_link_options(-Wl,--wrap=pvPortMalloc)
    # The Bluetooth host's HCI monitor hook, which the build turns on with
    # CONFIG_BT_DEBUG_MONITOR, records into RAM for `bletrace` instead of
    # printing to an unconnected UART (tang_ble_trace.c).
    sdk_add_link_options(-Wl,--wrap=bt_monitor_send)
    # Public-address Bluetooth devices are kept out of the controller's
    # resolving list (ports/bl616/tang_ble.c __wrap_bt_id_add).
    sdk_add_link_options(-Wl,--wrap=bt_id_add -Wl,--wrap=bt_id_del)
    # The firmware's build identity: the commit, plus a hash of any uncommitted
    # changes, regenerated on every build so it cannot go stale (see
    # cmake/tinytang_build_id.cmake).  `platform` and the startup banner print
    # it, which is what lets an install be confirmed from the host.
    set(TINYTANG_BUILD_ID_DIR "${CMAKE_BINARY_DIR}/tinytang")
    add_custom_target(tinytang_build_id ALL
        COMMAND ${CMAKE_COMMAND}
                -DSRC=${CMAKE_CURRENT_SOURCE_DIR}
                -DOUT=${TINYTANG_BUILD_ID_DIR}/tinytang_build_id.h
                -P ${CMAKE_CURRENT_SOURCE_DIR}/cmake/tinytang_build_id.cmake
        BYPRODUCTS ${TINYTANG_BUILD_ID_DIR}/tinytang_build_id.h
        COMMENT "TinyTang build identity")
    add_dependencies(app tinytang_build_id)
    target_include_directories(app PRIVATE ${TINYTANG_BUILD_ID_DIR})
endif()

project(tinytang)
