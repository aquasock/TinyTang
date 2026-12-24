# TINYTANG TECHNICAL REFERENCE

> **Project:** TinyTang
> **Purpose:** The authoritative lookup for externally defined facts this project depends on: the board's wiring and fitted parts, the BL616's registers and memory, the interface contract of the FPGA cores we boot, the contracts of the external projects we embed, and the behaviour of the vendor tools.
> **Authority:** Per `.ai/core.md`, consult this file before looking anything up online, and open the record behind any hardware fact before acting on it. A record is authoritative to the extent of its `status` and cited `sources`. When a better or newer source is found online, add or revise a record and notify the user.

This file records what an outside source (a datasheet, schematic, vendor SDK, vendor tool, or external repository) says, plus hardware observations that confirm or refute it. It does not record project history, build results, or discussion; those belong in `core-log.md`. It does not record project design choices unless an external fact forces them.

Some records are negative results — facts about what this hardware *cannot* do, or an open defect's ruled-out causes. They are recorded because each cost a session to establish and each would otherwise be re-litigated: see USB-002, USB-003, NEST-002, BLE-007 and BLE-017.

---

## 1. AI operating rules

```yaml
schema_version: 1

record_kinds:
  - DEVICE      # FPGA silicon: part, revision, identification
  - BOARD       # Tang Console 138K board: pins, parts, clocks, wiring, power
  - SOC         # BL616 microcontroller: address map, USB block, power domains
  - USB         # USB behaviour on this board: roles, VBUS, speeds, stack lifecycle
  - FLASH       # BL616 flash layout and boot image format
  - PROTOCOL    # the BL616 <-> loaded FPGA core UART contract
  - EXTERNAL    # interface contracts owned by other projects
  - TOOLCHAIN   # Bouffalo SDK, CherryUSB, Gowin EDA, RISC-V toolchain

statuses:
  VERIFIED:   "Primary source cited AND confirmed on this project's hardware or tools."
  SOURCED:    "Primary source cited; not yet confirmed on this project's hardware or tools."
  INFERRED:   "Derived from secondary sources, reverse inspection, or consistent observation; no primary source. Flag before relying on it."

rules:
  - "One fact or one tightly coupled fact group per record."
  - "Every record cites at least one source with enough detail to re-check it: repository path plus commit, file, symbol, register name, or tool version."
  - "Separate what the source says (statement) from what it means for this project (consequence)."
  - "Diagnostic or implementation limits chosen by this project are never recorded as standard or device limits."
  - "A record holds what is true now. When a fact changes or proves wrong, edit the record in place: revise statement and consequence, update verified_date and sources, and end verification with 'Revised <date> (core-log entry N): <what changed>'. Git and core-log.md keep the history; this file does not."
  - "Before acting on a record, check that the code paths and symbols it cites still exist; fix the record in the same cycle if they do not."
  - "Never reuse a record_id. When a record is folded into another, or split, move its id to the retired-id table in section 8 with the record that now holds its facts, after checking that every fact still true has been carried across."
  - "An INFERRED record must say how it was inferred, in verification."
  - "A negative result is a fact. Record what the hardware cannot do with the same rigour as what it can, and say how many attempts established it. An open defect may be recorded as its established facts and ruled-out causes, with any lead labelled as a lead."
  - "When an online lookup was needed because this file had no answer, add the finding here with the existing syntax, then notify the user if the source is newer or more valid than a record already here."
  - "Use technical names (GW5AST-138, BL616, CDC, OTG). The user's conversational names are not used in this file."
```

---

## 2. Topic catalog

Topic IDs are the `record_id` prefix. An entry reserves a name; it does not claim coverage.

```yaml
- topic_id: DEV
  name: "GW5AST-138 FPGA device"
  description: "The FPGA fitted to the Tang Console 138K: identification and the bitstreams built for it."

- topic_id: BRD
  name: "Tang Console 138K board"
  description: "Board wiring, fitted parts, clocks, power inputs, and the FPGA pin assignments this firmware depends on."

- topic_id: PMOD
  name: "PMOD sockets and the tinytang.ini contract"
  description: "The dock's two PMOD sockets, the seating-orientation rule, and the tinytang.ini contract that tells the core what is attached; the pin map and the personality registry are kept in Tang-Phosphor."

- topic_id: BL6
  name: "BL616 microcontroller"
  description: "The board's companion MCU: peripheral base addresses, the USB OTG block, the allocator, and the always-on domain."

- topic_id: USB
  name: "USB behaviour on this board"
  description: "What the BL616's USB port does and does not do here: roles, VBUS, negotiated speeds, and the lifecycle of the stacks."

- topic_id: FLS
  name: "BL616 flash layout and boot image"
  description: "Where the application lives, how a boot header is validated, and what a soft reset leaves behind."

- topic_id: PROT
  name: "BL616 to FPGA core UART contract"
  description: "The frame format and command set a loaded Tang core expects on the board's UART1, and the on-screen text page it exposes."

- topic_id: NEST
  name: "nestang (external project)"
  description: "nand2mario's NES core for Tang boards: its FPGA-side USB host, its board targets, and the outputs it leaves unconnected."

- topic_id: TCTL
  name: "Tang-Control (external project)"
  description: "The reference BL616 firmware for this board: how it drives the OSD, and how it configures the OTG connector."

- topic_id: TDSH
  name: "TinyDesk Shell (external project)"
  description: "The shell this firmware runs: version, scripting language, and the terminal control sequences it emits."

- topic_id: TDESK
  name: "TinyDesk (external project)"
  description: "The desktop environment embedded in this firmware: its port surface, memory model, app set, and host contracts."

- topic_id: EXTCTL
  name: "Extended FPGA control protocol"
  description: "The versioned 0x10 register channel, the 0x12 validated block write, and the 0x11 stop-and-credit stream, as defined by the Tang-Control family."

- topic_id: PHOS
  name: "Phosphor audio loader"
  description: "The SD-card layout, playlist and metadata contract for the Phosphor core, and the handover and artwork rules its streaming depends on."

- topic_id: PROV
  name: "Provenance and attribution"
  description: "The family lineage this project descends from, and the licence and notice obligations that follow from the code it inherits or vendors."

- topic_id: PSX
  name: "Tang-PSX (external project)"
  description: "Facts harvested from Tang-PSX's reference as that project is archived: the device revision and resources, the FPGA end of the core link, the module's JTAG and UART header, the dock's SDRAM, and the measured core-state behaviour of the transport."

- topic_id: BLE
  name: "Bluetooth LE on the BL616"
  description: "The BL616's own radio: the board's antenna path, the SDK's controller libraries and host stack, how its GATT client behaves against a real HID device, and which input devices can be used at all."

- topic_id: TOOL
  name: "Toolchain behaviour"
  description: "Bouffalo SDK, CherryUSB, Gowin programmer, and RISC-V toolchain behaviour that affects correctness, plus the provenance and licence of code vendored into this project."

- topic_id: WII
  name: "Wii extension controllers"
  description: "The controllers on the USB-A port's Wii adapter: how one is woken and identified, the nunchuck's report and its use as the pointer, and the Classic Controller's different format."

- topic_id: KIWI
  name: "Kiwix offline archives"
  description: "The openZIM container Kiwix publishes, how its clusters are compressed and where redirects hide, the trims a Wikipedia download comes in, and the FAT32 limits a converted pack on this card must respect."

- topic_id: GBA
  name: "TinyGBA cartridges"
  description: "Loading Game Boy Advance cartridges into a GBA core from the card: the frame protocol the core's loader speaks, the save-hardware configuration the core needs and how the cartridge declares it, and what a save does and does not survive."
```

---

## 3. Active routing

| Question | Consult first | Fast records |
|---|---|---|
| Which FPGA is on this board, and how is it identified on the wire? | DEV | DEV-001 |
| Which core image belongs on this board? | DEV | DEV-002 |
| Does the FPGA keep its core across a power cycle? | DEV | DEV-006 |
| What is stored in the FPGA's own configuration flash, and who put it there? | DEV | DEV-007 |
| Does this project run AE350 RISC-V code, and how does it get there? | DEV | DEV-004 |
| Is there a core with no emulator for TinyDesk to sit on? | DEV | DEV-005 |
| Which FPGA pins are the JTAG programmer's? | BRD | BRD-001 |
| Why does the SD card fail to mount, and can the FPGA use it? | BRD | BRD-002 |
| Where do the two USB-A controller ports go? | BRD | BRD-003 |
| What is the onboard USB debug bridge? | BRD | BRD-004 |
| Does the board need a particular power input? | BRD | BRD-005 |
| How is a 1S 18650 connected to J5 and charged? | BRD | BRD-010 |
| What decides whether the board comes up one-wire or two-wire? | BRD | BRD-006, USB-009 |
| How can one-wire or two-wire be chosen on the bench without moving the power cables? | USB | USB-009 |
| Can one-wire and two-wire run together? | BRD | BRD-007 |
| Can a Raspberry Pi HAT go on the dock's 40-pin headers? | BRD | BRD-008 |
| How is the BL616 recovered if a firmware stops it before USB comes up? | BRD | BRD-009 |
| Where are the board's PMOD sockets, and how are their pins numbered? | PMOD | PMOD-001 |
| How does the core learn what is seated in the PMOD sockets? | PMOD | PMOD-002 |
| Which register selects a PMOD personality, and what are the values? | PMOD | PMOD-004 |
| Which declarations passed on this dock, including the encoder's lower row and PmodVGA header order? | PMOD | PMOD-006 |
| How does this firmware read /tinytang.ini, which module names does it accept, and is I2S2 a personality? | PMOD | PMOD-006 |
| Where is the desktop core's I2C bus, and why may a scan miss the Wii controller? | BRD | BRD-011, BRD-003 |
| Which channel of the I2C switch holds each device, and how is one selected? | BRD | BRD-012 |
| Why does the whole I2C chain stop answering at every address? | BRD | BRD-011 |
| How is the cap-touch sensor on channel 7 read? | BRD | BRD-015 |
| Why does a register read return the wrong register? | BRD | BRD-015 |
| How is the solenoid board reached, and which of its pins can be inputs? | BRD | BRD-013, BRD-012 |
| Why does a solenoid output's LED stay dark, and what can a stage carry? | BRD | BRD-014 |
| What does the RYLR998 LoRa module need, and is it still supported? | PMOD | PMOD-008 |
| Where are the USB OTG registers, and which bit is which? | BL6 | BL6-001 |
| How much RAM does the BL616 have? | BL6 | BL6-002 |
| How do I read free heap? | BL6 | BL6-003 |
| Why do xPortGetFreeHeapSize() and friends fail to link? | BL6 | BL6-004 |
| Is there any real-time clock, and where does the desktop clock come from? | BL6 | BL6-005, BRD-011 |
| How do I read the CPU clock? | BL6 | BL6-006 |
| Why is the FPGA link slower than its baud rate? | BL6 | BL6-007 |
| Why did a crash or assert freeze the board silently, and what catches it now? | BL6 | BL6-008 |
| What happens now when the heap runs out, and why did loading cores use it up? | BL6 | BL6-009 |
| Why does an allocation fail with free memory left, and why did phosphor.tdsh stop loading? | BL6 | BL6-010 |
| Which UART1 rates can the BL616 make exactly, and why not 12 or 16 Mbaud? | BL6 | BL6-011 |
| What takes the RAM, and how much heap does a build have? | BL6 | BL6-012, BL6-013, BL6-010 |
| How does the desktop reach the HDMI layer, and where did its screen copies go? | BL6 | BL6-013 |
| What speed does the console negotiate? | USB | USB-001 |
| Can the OTG block tell me what is on the other end of the cable? | USB | USB-002 |
| Can the OTG connector power a keyboard? | USB | USB-003 |
| Is it safe to re-register the console's endpoints? | USB | USB-004 |
| Why is there no host deinit, and what must be done by hand? | USB | USB-005 |
| How do I tell whether a host is attached? | USB | USB-006 |
| Why is TinyDesk on HDMI laggy with the computer attached? | USB | USB-007 |
| Why does the console vanish when the Bluetooth radio starts? | USB | USB-008 |
| Where does the application live in flash, and what does a soft reset do? | FLS | FLS-002 |
| What does a watchdog reset do, and where is a crash record kept across it? | FLS | FLS-003 |
| Which BL616 loader does the board have, and where are the full flash backups? | FLS | FLS-004 |
| Where is the Bluetooth antenna, is one fitted, and how well does the radio work without one? | BLE | BLE-001 |
| Which SDK Bluetooth library does this firmware need, and what does Bluetooth cost? | BLE | BLE-002 |
| Why does a UUID-filtered GATT discovery find nothing? | BLE | BLE-003 |
| Why does a subscription's notify callback get a NULL report? | BLE | BLE-004 |
| Why does the BLE host hang partway through setting up a device? | BLE | BLE-005 |
| What does the Logitech K950 expose over Bluetooth LE? | BLE | BLE-006 |
| Which Bluetooth input devices can the board use? | BLE | BLE-007 |
| Why does a Bluetooth keyboard need its own liveness rule and its own pointer mode? | BLE | BLE-008 |
| What does the Logitech M750 mouse expose over Bluetooth LE? | BLE | BLE-009 |
| Why does a GATT subscribe fail with -EALREADY after a bonded device reconnects? | BLE | BLE-010 |
| How does the host reconnect a paired device, and why is there no bt_le_set_auto_conn? | BLE | BLE-011 |
| Where are Bluetooth pairings kept, and how do devices come back after a reset? | BLE | BLE-012 |
| What does a failed re-encryption mean, and when is a stored key dropped? | BLE | BLE-012 |
| How much heap does the running Bluetooth stack take? | BLE | BLE-014 |
| What does the Xbox Wireless Controller expose, and how is it put in pairing mode? | BLE | BLE-015 |
| What is in the Xbox controller's input report? | BLE | BLE-016 |
| Why does the Xbox controller not work here, and what has been ruled out? | BLE | BLE-017 |
| How is a combo keyboard and touchpad used on the board? | BLE | BLE-019, BLE-007 |
| Can the board see Classic Bluetooth gamepads? | BLE | BLE-020, BLE-002 |
| Can the board connect a Classic gamepad, and what does the 8BitDo send? | BLE | BLE-021, BLE-020 |
| How do I pair a Classic gamepad, and how does it drive the console and the desktop? | BLE | BLE-023, BLE-021 |
| How does the desktop's Bluetooth window pair, turn off and forget a Classic pad? | BLE | BLE-023, TDESK-015 |
| How does a Bluetooth pad reach a game core such as TinyNES? | BLE | BLE-023, PROT-002 |
| Why is a Classic PIN request answered negatively, or never reaches the host? | BLE | BLE-024 |
| Why does an LE pair or connect say "could not start connection" until a reboot, or a reconnected device stop reporting? | BLE | BLE-025 |
| How do the operator's pads, keyboards, mice and speaker pair and report? | BLE | BLE-022, BLE-021 |
| Why does a Bluetooth connection assert and reset the board? | BLE | BLE-018 |
| What is the frame format a loaded core expects? | PROT | PROT-001 |
| Which commands does a loaded core understand? | PROT | PROT-002 |
| Which UART and rate reach a loaded core? | PROT | PROT-003 |
| What is the layout of the core's on-screen text page? | PROT | PROT-004 |
| Why does the screen go black when the OSD is on? | PROT | PROT-005 |
| How could a controller navigate a menu? | PROT | PROT-006 |
| Why can a ROM load end in a black screen with no error? | PROT | PROT-007 |
| What shows on screen between a core loading and the desktop painting? | PROT | PROT-008 |
| Why are there marks down the left edge of the desktop layer? | PROT | PROT-009 |
| How does ae350run load a program and a file into a TinyNES core's AE350? | PROT | PROT-010 |
| How does a program under ae350run read card files, take input and keep its saves on the card? | PROT | PROT-012 |
| Why can't a modern keyboard work on the USB-A ports? | NEST | NEST-001, NEST-002 |
| How does Tang-Control draw and navigate its OSD? | TCTL | TCTL-001 |
| How does Tang-Control configure the OTG connector? | TCTL | TCTL-002 |
| What is Tang-Control's device identity, and is it stock firmware? | TCTL | TCTL-004 |
| What are 1-wire and 2-wire, and which port is the CDC? | TCTL | TCTL-005 |
| Which cores exist, and where do their images live? | TCTL | TCTL-006 |
| What commands did the retired host client offer? | TCTL | TCTL-007 |
| How was the BL616 reflashed without a BOOT button? | TCTL | TCTL-008 |
| What diagnostic counters did the RX path keep? | TCTL | TCTL-009 |
| Which helper scripts existed, and what did each do? | TCTL | TCTL-010 |
| What is the versioned register protocol over the core UART? | EXTCTL | EXTCTL-001 |
| What is the validated block write? | EXTCTL | EXTCTL-002 |
| What is the stop-and-credit stream, and how does it back-pressure? | EXTCTL | EXTCTL-003 |
| Do peek and poke work with nand2mario's cores? | EXTCTL | EXTCTL-004 |
| How must a request/response transaction be serialised on the shared link? | EXTCTL | EXTCTL-005 |
| Where do audio files go, and which formats play? | PHOS | PHOS-001 |
| What playlist syntax and limits apply? | PHOS | PHOS-002 |
| How is track metadata chosen, and how is non-ASCII text handled? | PHOS | PHOS-003 |
| How is a FLAC track sent, and how do tracks join without a gap? | PHOS | PHOS-004 |
| How does the Phosphor core receive cover art? | PHOS | PHOS-005 |
| Does the merged Phosphor core decode WAV or FLAC in the FPGA? | PHOS | PHOS-006 |
| Why does the resident AE350 player hang before its first decode? | PHOS | PHOS-007 |
| Which resident player image is the qualified one, and how is it rebuilt? | PHOS | PHOS-008 |
| How is a track stopped on the merged core, and what do the sink's counters mean? | PHOS | PHOS-009 |
| Why does a song take many seconds to start, and how big a file can Phosphor play? | PHOS | PHOS-010 |
| Which register routes the stream to the AE350, and which Phosphor core does the firmware need? | PHOS | PHOS-011 |
| How would a resident AE350 player be handed tracks and stopped, and where does it publish its state? | PHOS | PHOS-012 |
| What did the unqualified resident gapless player teach about tracking and stopping tracks on the BL616? | PHOS | PHOS-013 |
| Which shell revision is this, and what can a script do? | TDSH | TDSH-004 |
| What rules does upstream set for this port: names, commands, patches, pull requests? | TDSH | TDSH-005 |
| Why did desktop scripts return without running, and how are their memory limits set now? | TDSH | TDSH-008 |
| Which sequences must a console mirror understand? | TDSH | TDSH-002 |
| What does TinyDesk need from a port? | TDESK | TDESK-013, TDESK-003 |
| How much RAM does the desktop need? | TDESK | TDESK-002 |
| Why does the Terminal window say "No shell backend in this build."? | TDESK | TDESK-004 |
| How is a shell hosted in the Terminal window? | TDESK | TDESK-005 |
| Why did the Terminal stop accepting input after reopening the desktop? | TDESK | TDESK-014 |
| How does TinyDesk launch the Network app, and how does this port put a Bluetooth window there? | TDESK | TDESK-015 |
| Why does the Editor take so much heap, and what limits does this port set? | TDESK | TDESK-016 |
| Why does Ctrl+S freeze the screen? | TDESK | TDESK-006 |
| Why are System Monitor and Task Manager blank? | TDESK | TDESK-007 |
| Which apps exist, and which are compiled here? | TDESK | TDESK-009 |
| Why is an app missing from the start menu, or why does Exit do nothing? | TDESK | TDESK-017 |
| Can the Files app delete a file with two keystrokes? | TDESK | TDESK-011 |
| Why is CONFIG_CHERRYUSB_HOST set with a device-only firmware? | TOOL | TOOL-001 |
| Which IDCODEs does the Gowin programmer accept? | TOOL | TOOL-002 |
| What versions are the build made from? | TOOL | TOOL-003 |
| Why must a bitstream be device-specific? | TOOL | TOOL-004 |
| Where is the USB-enumeration bisection kept? | TOOL | TOOL-005 |
| Which host tools exist, and what do they need? | TOOL | TOOL-006 |
| What code is vendored into this project, and under what licence? | TOOL | TOOL-007 |
| Which SDK components does this firmware link, and under what licences? | TOOL | TOOL-016 |
| Why was the open-flow core's HDMI dark, how is it fixed, and which flow builds the desktop core? | TOOL | TOOL-017 |
| Why did open-flow cores whose clk took SPINE17 or SPINE18 load dead? | TOOL | TOOL-021 |
| Is it safe to send a file to the board, or is the desktop holding the console? | TOOL | TOOL-011 |
| How is the board debugged one-wire, and what of TinyTang and TinyDesk is reachable then? | TOOL | TOOL-012 |
| How is a core deployed, debugged and exercised entirely over one-wire? | TOOL | TOOL-013 |
| Is there a JTAG path to the FPGA other than the BL616 and the FT2232? | TOOL | TOOL-014 |
| Can a FatFS call be made inside a critical section? | TOOL | TOOL-015 |
| Does the Bluetooth stack need attribution, and where are its notices? | TOOL | TOOL-016 |
| Why does the patch applier stop recognising a patch? | TOOL | TOOL-010 |
| How are the Bluetooth host, both firmware variants and a quick test run checked? | TOOL | TOOL-027 |
| Who is upstream of this project, and in what order? | PROV | PROV-001 |
| Does this project carry the licences and notices it owes? | PROV | PROV-005 |
| What licence is this project under, and what is the exception? | PROV | PROV-005 |
| Where is colibri, and what are its terms? | PROV | PROV-003 |
| What typeface is the logo set in, and may it be published? | PROV | PROV-006 |
| Which silicon revision is this board, and which revision is the core image? | PSX | PSX-001 |
| How much logic and block RAM does the device have? | PSX | PSX-002 |
| Which FPGA pins carry the core UART, and where is the board's clock? | PSX | PSX-003 |
| What is on the FPGA module's JTAG and UART header? | PSX | PSX-004 |
| What memory is on this board? | PSX | PSX-005 |
| How do I tell whether a core is loaded, and what is a core ID? | PSX | PSX-006 |
| How is a Wii extension controller woken, and what does it send before that? | WII | WII-001 |
| What does a nunchuck report, and how is it mapped to the desktop's pointer? | WII | WII-002, BLE-023 |
| How does a Classic Controller report its sticks, and how is it mapped to the desktop? | WII | WII-003, BLE-023 |
| How does the wired Classic drive TinyDesk over a running game core such as TinyNES? | WII | WII-003 |
| Why does an 8BitDo receiver look dead or stuck on the extension bus? | WII | WII-004 |
| Can the board open a Kiwix .zim archive directly? | KIWI | KIWI-001 |
| Why is a TinyKiwix pack one big text file plus wiki.NNN chunks? | KIWI | KIWI-004, KIWI-001 |
| How do ZIM redirects such as "USA" survive the conversion? | KIWI | KIWI-002 |
| Which Wikipedia trim should be downloaded, and how big is it? | KIWI | KIWI-003 |
| Do Kiwix's Gutenberg archives hold readable book text? | KIWI | KIWI-005 |
| Which Kiwix collections are web apps rather than articles? | KIWI | KIWI-006 |
| Which USB-C socket carries the debug bridge, and why does the FPGA socket show no device? | BRD | BRD-016 |
| Which Tang boards does this project have, and how do they differ? | BRD | BRD-017, BRD-009 |
| Why does the one-wire UART go silent after a few loads while JTAG still works? | TOOL | TOOL-028 |

---

## 4. Fast lookup index

One line per live record, in the order of section 5. Retired ids are in section 8.

```yaml
DEV-001: "The FPGA is a GW5AST-138; its JTAG IDCODE is 0x0001081b, reported as ID=0001081b on every tangload"
DEV-002: "cores/console138k/nestang.bin is 4,593,044 bytes and byte-identical to nand2mario's generated console138k artifact (GW5AST-138B)"
DEV-004: "A core bitstream can carry AE350 RISC-V software: the program is compiled to a hex file and read into a boot ROM inside the design with $readmemh, so it is synthesised into the bitstream and arrives with tangload; the firmware loads whole images and never AE350 code as an artifact of its own"
DEV-005: "The menu core is the console138k design with nestang's NES machine not instantiated: MENU_CORE in src/boards/console138k_menu.v, selected by build.tcl's third `menu` argument; it answers CORE_ID 1, the same value the patched NES core answers, and is about four fifths smaller in logic while its bitstream is only ~2.5 percent smaller; retired with its patch in core-log entry 25, the desktop core being the host"
DEV-006: "The FPGA is not empty at power-up: with no tangload it is already running a core that answers core ID 0 on the UART and shows a TangCore splash on HDMI, so it configures itself from storage of its own; boot.tdsh replaces it within seconds, and every boot reloads this project's core (tangload, fpga, nesload for a cartridge)"
DEV-007: "The FPGA's 16 MB XTX configuration flash (JEDEC 0b 40 18) holds one image at offset 0, 1,084,246 B, a compressed GW5AST-138 bitstream matching no TangCore 0.9 core; TangCore's installer and firmware never write that flash, so it is most likely the factory splash core"
BRD-001: "BL616 to FPGA JTAG: TMS GPIO0, TCK GPIO1, TDO GPIO2, TDI GPIO3"
BRD-002: "The SD card is switched between the FPGA and the BL616 by GPIO 16, high for the BL616; without it f_mount returns FR_NOT_READY (3); the card's power is not switched"
BRD-003: "The USB-A ports are FPGA pins, all LVCMOS33: H13/G13 (usb1, the populated port) and M15/M16 (usb2, whose 0R links are not fitted on a stock dock), each with 15 kOhm pull-downs on the dock; since desktop ABI 1.5 H13/G13 is the desktop core's I2C bus (BRD-011)"
BRD-004: "The onboard debug bridge is a SIPEED FT2232 (0403:6010, product 'USB Debugger'), a separate USB path from the BL616's CDC"
BRD-005: "The board has two power inputs and runs on either; a power cycle is unplugging both and restoring power first"
BRD-006: "Which firmware the BL616 runs is chosen at a cold power-up: with the power input it runs TinyTang and the CDC (two-wire); on the OTG cable alone it comes up as the vendor's FT2232 USB Debugger (one-wire) and TinyTang does not run; removing the power cable from a running board changes nothing, since the OTG cable keeps it powered. Revised 2026-10-29: the mode is not decided by the power input alone -- with the board powered through the OTG cable, making all four conductors at once lands on the FT2232 while making GND and VBUS first and the data pair after the boot lands on the CDC (USB-009)"
BRD-007: "One-wire and two-wire cannot be combined: by the user's account the board's modules are powered from one input or the other, never both, and making the two work together was tried at length in the earlier projects without success; no written record of that work was found"
BRD-008: "The dock's two 2x20 2.54 mm headers are the SDRAM connectors J9 (SDRAM0) and J10 (SDRAM1), MiSTer-style: FPGA I/O on pins 1-10, 13-28 and 31-40, +5 V on pin 11, ground on pin 12; they are not Raspberry Pi headers, and a Pi HAT fitted directly would put the board's 5 V on a HAT signal and short eight FPGA pins through the HAT's ground pins"
BRD-009: "The BL616 has a BOOT button inside the case for its ROM bootloader, which then enumerates as 349b:6160 on /dev/ttyACM0; a first install or a recovery writes only the application at 0x40000 with BLFlashCommand --flash --write --start=0x40000 --len=0x<hex size> --file, never make flash, which would overwrite Sipeed's loader at 0x0; without --flash and --len the tool writes nothing"
BRD-010: "J5 is a 2x2 2.00 mm socket shared by a 1S 3.7 V Li-ion cell (4.2 V maximum, TP4057 charger) and the differential speaker; looking into the socket, GND is top left and +BATT top right, the speaker pair the bottom row; the bottom-side GND/BAT silkscreen is swapped, and a 2S pack must never be used"
BRD-011: "From desktop ABI 1.5 the desktop core's I2C bus is the populated USB-A pair, SDA D+ H13, SCL D- G13, open-drain with the FPGA pull-ups, through Adafruit's Wii adapter; the DS3231 answers at 0x68 and holds UTC for the desktop clock; a Wii controller at 0x52 stretches SCL and sends 0xff after a repeated START, so the engine waits on SCL (1 ms timeout) and reads with STOP, 200 us, then a separate read; tangi2c scan still misses 0x52, which tangi2c read reaches; a crossed SDA/SCL pair anywhere upstream of the switch silences every address, which the firmware cannot tell from an absent chain"
BRD-012: "A TI PCA9548A at 0x70 sits between the USB-A pair and the devices: one channel at a time, channel 0 the Wii adapter 0x52, channel 6 the DS3231 0x68, channel 7 an Adafruit MPR121 cap-touch breakout at 0x5a since 2026-10-30, channels 1 to 5 unassigned; the firmware routes 0x52 and 0x68 by address, `tangi2c mux` selects any other, and a game core is given channel 0 before it is loaded"
BRD-013: "Adafruit's MCP23017 8xMOSFET board answers at 0x20 on channel 7 through the unchanged engine, with the datasheet's power-on registers; GPB0 to GPB6 are its inputs, GPB7 and GPA7 are output only by DS20001952D Rev D, and nothing on the Tang can reset it, so its latches survive every BL616 reset and core change"
BRD-014: "Each output is an AO3406 low-side switch on GPAn with a 10 kOhm gate pull-down, a 1N4148 flyback and a red LED to V+; V+ comes only from X1, so an unpowered board lights nothing, and the AO3406's on-resistance is specified only at 4.5 V gate drive and above"
BRD-015: "The MPR121 12-key cap-touch breakout answers at 0x5a on channel 7, is configured by register writes with Adafruit's init sequence, and is read only at register 0x00 because this engine's STOP-based read cannot random-access a part that clears its register pointer on STOP; every access must re-select channel 7 and be retried"
BRD-016: "The MCU USB-C socket is the FT2232's JTAG and USB-UART (/dev/ttyUSB1); the FPGA socket is bare pins where nothing enumerates unless the design has a USB core"
BRD-017: "A second Tang Console 138K, BL616 chip ID 7488a8691d89, FPGA revision C; factory BL616 flash byte-identical to the first board's; runs the same firmware, cores and DDR3 image unchanged"
PMOD-001: "Two PMOD sockets: PMOD1 beside HDMI on W19 W20 F19 F20 E22 D22 E21 D21 and PMOD0 on V18 V19 G21 G22 F18 E18 C22 B22, all LVCMOS33; Sipeed interleaves the rows, so IO0/2/4/6 are Digilent pins 1-4 and IO1/3/5/7 are pins 7-10, and flipping a module swaps pins 1-4 with 7-10"
PMOD-002: "/tinytang.ini at the SD root carries Tang-Phosphor's socket contract (pmod0/pmod1 plus _flip, flat under [tang]); modules carry no ID pins, so presence can never be detected; this firmware parses it (tang_ini.c) but, by the user's choice, reads only `layout = i2s2_oled | vga` under [tang], two fixed layouts with every module right side up, and refuses the per-socket keys"
PMOD-004: "On the merged Phosphor core the socket control register is 0xc0: hold 0, PMOD0 personality 7:4, PMOD1 11:8, flips 12/13; personalities 0 none, 1 oledrgb, 2 vga J1, 3 vga J2, 4 rotary encoder; both sockets power up released, so a host must declare them; the bring-up core has the same layout at 0x10, which is not extended frame type 0x10"
PMOD-006: "tangload declares /tinytang.ini's layout to core 0x50 at ABI 1.8+ and 0x54 as each core's own word (tang_ini_word): vga 0x0230 on both, i2s2_oled 0x0510 on Phosphor and 0x0010 (OLED alone) on the desktop core, which refuses i2s2; i2s2_oled on the desktop core is qualified at 0x0010 (core-log entries 22 and 23) and 0x0510 on Phosphor is not; earlier per-socket declarations qualified: I2S2 on PMOD0 0x0050; encoder face up on PMOD1 pins 7-12 needs flip=yes, 0x2400, or 0x2410 with OLED on PMOD0; PmodVGA face up has J1 on PMOD1 and J2 on PMOD0, 0x0230; missing-file release and unknown-module refusal pass; since desktop ABI 1.5 the desktop core 0x54 takes only none/oledrgb per socket or the VGA pair, refusing any other word whole, and since ABI 1.6 it also takes personality 8, the LoRa UART, with the other socket released (bitmap 0x0000010f, PMOD-009); its I2C and i2c_uart personalities (6 and 7) were removed, the bus moving to USB-A (BRD-011)"
PMOD-008: "Reyax RYLR998 at 868/915 MHz, 5-pin header 1 VDD 2 NRST 3 RXD 4 TXD 5 GND, 8N1 115200 default, AT commands answering +OK/+ADDRESS=/+BAND=/+NETWORKID=/+PARAMETER=/+VER=/+CRFOP= and +ERR=1 for an unknown command; its parser needs a command as one back-to-back line; TinyTang has had no transport for it since core-log entry 23"
PMOD-009: "Personality 8, desktop ABI 1.6: an 8N1 UART on a socket's lower row -- NRST pin 8, TX pin 9, RX pin 10 -- with the register window at 0x170/0x174/0x178/0x17c and a hold bit, because a byte-at-a-time command makes the RYLR998 answer +ERR=1 per byte; the word is 0x0080 or 0x0800 and 5 stays the Phosphor core's I2S2"
BL6-001: "USB_BASE 0x20072000; OTG_CSR +0x80 (ID 21, CROLE 20, SPD 23:22, VBUS_VLD 19, A_SESS 18, B_SESS 17, A_BUS_DROP 5, A_BUS_REQ 4); PDS usb_ctl 0x2000E500 (IDDIG 5, DRVBUS_POL 4)"
BL6-002: "OCRAM is 320 KB at 0x20FC0000 and WRAM 160 KB at 0x21010000; the efuse reports psram_info 0 on this QFN40 part, so it cannot drive PSRAM at all and CONFIG_PSRAM would hang the boot"
BL6-003: "SDK 2.3.36's mm.h: TLSF heaps OCRAM and WRAM in g_mem_manager; kfree_size(0), kmax_free_size(0) and kmin_free_size() (a true low-water mark, tracking on in defconfig); tang_heap_info() sums total_size"
BL6-004: "xPortGetFreeHeapSize() and xPortGetMinimumEverFreeHeapSize() do not exist in this build; using them fails at link time"
BL6-005: "There is an HBN always-on RTC counter (HBN_Enable_RTC_Counter, HBN_Get_RTC_Timer_Val) with a selectable 32 kHz source: a counter, not a calendar, and no battery"
BL6-006: "bflb_clk_get_system_clock(BFLB_SYSTEM_CPU_CLK) returns the CPU clock"
BL6-007: "bflb_uart_putchar() reads the millisecond timer before every byte for its 100 ms timeout, costing about 7.5 us of CPU per byte here, which capped UART1 near 133 KB/s at 5 Mbaud; filling the TX FIFO from its free count reaches the wire rate"
BL6-008: "On SDK 2.3.36 exception_entry prints to an unconnected UART and spins, the FreeRTOS trap handler passes it masked mcause, the weak assert/stack/malloc hooks abort, an unknown device name asserts and the controller's platform_reset jumps to address 0; tang_crash.c wraps exception_entry and platform_reset and defines the hooks. The fork's allocator spun with interrupts off; 2.3.36's returns NULL"
BL6-009: "kmalloc and krealloc are wrapped with --wrap to count refused requests (tang_heap.c; 2.3.36 already returns NULL); every tangload leaked 4 KB (the JTAG programmer's unused fbuf_cached) until that was fixed; script workers are capped at 16 KB of stack (TDSH_SCRIPT_TASK_STACK=16384), and a cartridge script uses 10,728 B; a krealloc its own heap refuses is moved to the other (BL6-010)"
BL6-010: "SDK 2.3.36 splits the heap into OCRAM and a 32 KB WRAM heap; krealloc stays in its block's heap and FreeRTOS stacks come only from OCRAM, so phosphor.tdsh's 1,056 B line table was refused with WRAM free; tang_heap.c moves such a block and wraps pvPortMalloc to take any heap, but a script started from the desktop could still be refused its worker or its line table, so no desktop path runs one any more: Phosphor's Load and the TinyNES Library load in-process, and the open-handler rule is gone; bletrace allocates its 16 KB only while capturing"
BL6-011: "UART1 is clocked from the 40 MHz crystal (GLB_Set_UART_CLK with HBN_UART_CLK_XCLK in board.c) and bflb_uart_init rounds 40 MHz over the baud rate to a whole divider, so the exact rates are 40 MHz over n: 2, 5, 6.67, 8, 10 and 13.3 Mbaud; 12 and 16 Mbaud both come out as 13.3"
BL6-012: "Static RAM is measured from the link map with tools/ram_report.py; buffers used only during an update, a core load, a tangput or tangget, an AE350 run, a scan or a duration read are now taken from the heap for that operation, the Gutenberg app's tables while its window is open, and the BLE log ring is 32 lines: 45 KB back on the ordinary build and 74.5 KB on the Classic build, whose heap rose from 76,552 bytes (42,828 free) to 151,112 (95,468 free with the radio up)"
BL6-013: "While the desktop runs, TinyDesk hands its composed cells to the desk layer (TinyDesk patch 0005, td_set_local_display) instead of ANSI through a VT emulator; the console's emulator and shadow (30 KB) are on the heap only while the console is on the layer, the Terminal app's screen (15.8 KB) only while a window shows it (patch 0006, TD_TERMINAL_KEEP_SCREEN=0, output while closed is dropped), and TD_SCREENS=1 drops the second terminal (4.3 KB): 50,005 bytes of static RAM, heap 201,112 on the Classic build"
USB-001: "The CDC console negotiates USB 2.0 High Speed, 480 Mbps (lsusb -t); CONFIG_USB_HS sets CDC_MAX_MPS 512, which is legal only at HS"
USB-002: "No role signal follows the cable: OTG_CSR's ID bit tracks the forced configuration (PDS IDDIG), not the connector"
USB-003: "The OTG connector does not source VBUS: A_BUS_REQ is set and nothing comes out, in both DRVBUS_POL polarities, and a device that reacts to power stayed dark for 60 s"
USB-004: "usbd_add_endpoint() assigns by endpoint index, not by appending, and usbd_deinitialize() resets intf_offset and calls usb_dc_deinit(), so tdsh_bl616_console_init() is safe to call again"
USB-005: "There is no host deinit in the SDK: usbh_deinitialize() is software-only, and usb_hc_low_level_init() has no counterpart, so the port must be returned to device mode by hand"
USB-006: "CherryUSB fires USBD_EVENT_CONFIGURED on enumeration and USBD_EVENT_DISCONNECTED when the host goes away: the usable host-present signal"
USB-007: "An IN packet leaves only when the host reads, which it does only while a program has the port open; enumerated but unread, the console's old flush spun a million yields per packet and stalled every writer, including the desktop on HDMI. Writes now require DTR and wait at most 50 ms"
USB-008: "Starting the Bluetooth radio takes the BL616's USB device down while the CPU keeps running, and re-asserting its clock with GLB_Set_USB_CLK_From_WIFIPLL plus a device re-init brings the console back as a fresh ffff:5454 with no power cycle (tdsh_bl616_console_restart())"
USB-009: "A USB-C to USB-C cable with its four conductors switched by relays, and CC spliced permanently, chooses the mode at a cold start: all four contacts made at once enumerates the SIPEED FT2232 (0403:6010, ttyUSB0/1, one-wire), while GND and VBUS first and the data pair after the boot enumerates the TinyTang CDC (ffff:5454, two-wire) at high speed on the same host port, about 7 s between the old device leaving and the new one arriving"
FLS-002: "Application at 0x40000 up to 0x1C0000 bytes (to the vendor data record at 0x200000), staging at 0x210000 below the crash record at 0x3FF000, since 2026-11-18; before that 0xE0000 with staging at 0x120000; boot header magic at 0x00/0x08/0x64, body length at 0x84, CRC-32 of the first 252 bytes at 0xFC; the commit runs from .tcm_code with interrupts off; the vendor loader boots images over 0x80000; a soft reset lands in the vendor loader, so a reflash needs a power cycle"
FLS-003: "A watchdog reset, like a software reset, lands in the vendor loader and comes up as the FT2232, so only a power cycle (which scrambles RAM) brings TinyTang back; the crash recorder keeps its record in the last flash sector, 0x3FF000"
FLS-004: "The BL616 loader at 0x0 is not TangCore 0.9's bl616_fpga_partner_console138k.bin (60,741 of 88,672 bytes differ); full backups of the BL616 and FPGA flashes are in /run/media/vash/GIT/Tang-Console-138K-backups with SHA256SUMS.txt"
PROT-001: "Frames are 0xAA len_hi len_lo type payload[len-1]; length is big-endian and counts the type byte; a length high byte >= 8 drops the core back to hunting for magic"
PROT-002: "Commands: 01 core ID, 02 config string, 03 joypad (core to BL616), 04 cursor, 05 text, 06 loading state, 07 ROM data, 08 overlay, 09 HID (the Bluetooth pads, BLE-023), 0a/0b floppy, 0c PS/2"
PROT-003: "BL616 UART1, TX GPIO 28, RX GPIO 27, 2,000,000 baud, 8N1"
PROT-004: "The text page is 32 columns by 28 rows of 8x8 cells from a full ASCII font (FONT[0:127][0:7]); column 0 draws in the cursor colour; the core's logo sits at LOGO_X 92, LOGO_Y 201"
PROT-005: "overlay selects the whole picture at the mixer (nes2hdmi.sv: if (overlay) rgb <= overlay_color), and a core comes out of reset with it on"
PROT-006: "The core sends its joypad state as response 0x03 every 20 ms when it changes, unconditionally, whether or not anyone asked"
PROT-007: "A ROM stream into a core that is not running is discarded with no error on either side and surfaces as a black screen; the fpga ID probe between the loads is the only detection"
PROT-008: "A loaded core comes out of reset with the overlay asserted, and while the desktop's wide layer is still disabled the compositor shows the core's legacy 32x28 text page instead - whose store, gowin_dpb_menu.v, is never initialised, so its power-on contents are what appears; the font is initialised, which is why the garbage reads as glyphs; osd clear blanks the page (28 rows of 32 spaces) and is issued after the fpga probe in boot.tdsh and boot-cart.tdsh"
PROT-009: "hdmi.sv's cx/cy name the pixel sent on the next clock and the stock rgb path is one register deep to match; the wide layer's deeper pipeline must address the store that many pixels ahead, wrapping at frame_width, or pixels 0-2 of each line show the previous line's blanking, which reads cell 0, and cell (0,0)'s glyph column is painted down the left edge"
PROT-010: "A TinyNES core's AE350 boot ROM takes a program over UART1 at 2 Mbaud: header TNL1, address, length, entry, image CRC-32 and header CRC-32, then 8 KiB blocks each with a CRC-32, each answered ACK 0x06 or NAK 0x15 and a reason; a program asks for a file with TinyNES WANT <addr> <bytes> and takes TNR1, the length and the file the same way; ae350run sends both; after TinyNES LINK the core speaks 0xAA frames, its text in type 0x20, and ae350run hands the link to the desk layer"
PROT-011: "The Tang's client for the node link: frames addressed to 1, ten attempts 1.2 s apart with the same sequence, and a wait that discards any complete message that is not the reply it asked for -- the node shares the radio with its own Reticulum traffic; the command is `node` because `tang` was taken"
PROT-012: "ae350run's card file service answers TinyVCMI FILE READ, STAT, LIST and INPUT, and since entry 86 WRITE and UNLINK, under /root/media/vcmi; WRITE takes a file in chunks of up to 4 KiB, each taken off the link whole and CRC-checked before the card is touched, and the last runs the battery saves' verified replace; WRITE and UNLINK reach only <name>/saves/; TinyExult's saves use it at about 60 KB/s"
NEST-001: "nestang's FPGA USB host is low-speed only, 1.5 Mbps, on two GPIO wires with external 15K pull-downs and a 12 MHz clock; its signalling engine is a 1072-byte ROM program"
NEST-002: "nestang wires only .game_snes from the FPGA host; the keyboard outputs key_modifiers and key1..key4 are unconnected, so a keyboard enumerates and is discarded"
TCTL-001: "Tang-Control's OSD is the BL616's work: overlay_cursor and overlay_printf are commands 0x04 and 0x05, and navigation is literal bit tests on the joypad word"
TCTL-002: "Tang-Control's default makes the OTG connector a USB host; TANG_USB_CDC_CONSOLE, supported only on console138k, makes it a CDC console instead"
TCTL-003: "Tang-Control documents the low-speed host's 15K pull-downs and its DS2-adapter support, and normalises extended baud rates to 2 Mbps before JTAG"
TCTL-004: "Tang-Control is a fork of nand2mario's firmware-bl616; its CDC command console and the transport protocols behind it are additions on a feature branch, and its USB identity is 0xFFFF:0x6160"
TCTL-005: "Three wiring modes: one-wire user (normal core use), one-wire diag (JTAG and UART straight to the FPGA through the FT2232 debug cable), two-wire debug (power plus the CDC cable in the board's bottom-left USB-C port)"
TCTL-006: "Cores: 1 NES/nestang.bin, 2 SNES/snestang.bin, 3 GBA/gbatang.bin, 4 MegaDrive/mdtang.bin, 5 SMS/smstang.bin, 6 PC-XT/pctang.bin, 0x50 Phosphor/phosphortang.bin; an image is looked for at cores/<board>/<name> then cores/<name>"
TCTL-007: "The retired host client offered ping, status, rxstats, caps, peek, poke, baud, stream, bench, put, get, ls, rm, mkdir and firmware; there is no rename"
TCTL-008: "No-BOOT update: patch the boot header (body length at 0x84, CRC-32 of the first 252 bytes at 0xFC), send it as a firmware command over CDC, power-cycle, then confirm app_sha256"
TCTL-009: "The RX task kept counters for bytes, joypad frames, FIFO overflows, FIFO high water, resync bytes, unknown frame types and longest poll gap; the rework adding interrupt-driven RX and a TX mutex fixed gamepad and OSD stutter"
TCTL-010: "Helper scripts being retired: tangctl.py, liveuart.py, liveuart_draw.py, print_uart.py, jtag.py, tdi_compare.py, crc16.sh and fs.py, which converts a Gowin .fs to .bin"
TCTL-011: "Tang-Control is the architecture of record for the Phosphor core and the cores after it, and is hardware-verified as a whole because this project was built from it; a record's own status still reports whether that specific fact was confirmed here"
TDSH-002: "The shell emits a closed set: CR, LF, ESC[2K, ESC[2J, ESC[H, ESC[<n>C, ESC[<n>D and SGR colour, and nothing else; a narrow-page renderer must treat CR as the start of the logical line"
TDSH-004: "TinyDesk Shell v0.1.6 at e85ad85 (tinydesk-project/tinydesk-shell), C11 and MIT: uScript 1.1.1 (variables, substitution, arithmetic, if/while/for, functions, pipes, redirection; no script arguments); optional columns() and read_byte_timeout() in tdsh_terminal_io_t, 80 columns without either; board.conf numbers are decimal or 0x hex, never octal"
TDSH-005: "Upstream STANDARDS.md (v0.1.6) binds ports: one prefix for every owned name (this port's is tang, still recorded upstream as not chosen), interface files named tdsh_platform_<platform>.c and the like, no edits inside submodules (carried patches only), pins at release tags, both repositories' host tests passing at the pin, prefixed or subcommand-style command names, and PRs that state the user-visible change, the platforms run on and passing tests"
TDSH-008: "Upstream's 64-variable 19 KB session and 32 KB stack made desktop scripts fail silently; a carried patch makes the limits overridable and TinyTang uses 48 variables, 32-byte names, 128-byte values and a 16 KB worker stack (8,328 B session, 8,584 B job), with independent copies per script; upstream issue #2"
TDESK-002: "Screen memory is TD_MAX_COLS x TD_MAX_ROWS x 8 bytes, twice; this port is 80x45 with scrollback 4 and 64 widgets, so 28,808 bytes a buffer and 57,616 for the pair"
TDESK-003: "TinyDesk's filesystem is ports/common/td_fs_stdio.c, written against stdio, dirent.h and sys/stat.h, so it lands on this port's FatFS syscall layer unmodified"
TDESK-004: "The Terminal app draws 'No shell backend in this build.' exactly when s_backend is NULL; td_terminal_set_backend() supplies it"
TDESK-005: "A Terminal backend is td_term_backend_t: start, read, write, user, set_user; the ESP32-C6 reference runs the shell in a task over two FreeRTOS stream buffers"
TDESK-006: "The Editor saves with Ctrl+S; the host HAL clears IXON so it arrives, and a board port has no termios, so the user's terminal eats it as XOFF and freezes the display"
TDESK-007: "td_run() returns after td_quit(); td_shutdown() restores the terminal"
TDESK-008: "Network, MQTT, Modbus and Software Update are built on proto/td_sock.c and proto/td_tls.c: POSIX sockets, esp_timer.h, and mbedTLS with esp_crt_bundle.h"
TDESK-009: "Nine start-menu apps plus a clock window: About, Counter, Editor, Files, Log Viewer, Settings, System Monitor, Task Manager, Terminal, and Date & time"
TDESK-011: "TinyDesk's delete confirmations, in the Files app and on desktop icons, focus their Delete button, so Delete then Enter (or Space) removes the selected file with no further step; deleting /root/scripts/boot.tdsh leaves the board on the FPGA's own core"
TDESK-013: "TinyDesk v0.1.5 at feaf841 (tinydesk-project/tinydesk), C11: the port surface is td_hal_t (read_byte, write, millis, sleep_ms plus context); the Terminal backend is start, read, write, resize, user, set_user; it pins the shell at 8456dd1, which this project matched until it moved to v0.1.6"
TDESK-014: "Terminal retains its started flag across td_shutdown(); a port that stops its shell at desktop exit must explicitly restart it on reentry, since reinstalling the same backend does not call start again"
TDESK-015: "TinyDesk launches apps by registered name: Settings' Network... button and the taskbar's network tray both call td_app_launch(\"Network\"), which does nothing when no app has that name, and the tray is drawn only when the port supplies td_net_ops_t; TinyTang's carried patch makes the button Bluetooth... launching its own Bluetooth app"
TDESK-016: "TinyDesk's Editor allocates TD_EDITOR_MAX + 1 bytes of text and an undo history of TD_EDITOR_UNDO bytes plus 128 records when it opens, about 25 KB at the 16 KB and 6 KB defaults, freed on close; TinyTang sets 8 KB and 2 KB, measured at 12 KB on the board, and larger files open read-only"
TDESK-017: "td_app_register holds TD_MAX_APPS descriptors (16 default) and answers -1 in silence past that, while the start menu lays its list into MENU_MAX 20 and reserves three slots below the separator, so it draws at most 20 minus the extras minus 3 apps yet offsets a chosen index by the number registered; td_quit has one caller, the menu's last entry, so at 19 apps the tail was dead, and this port raises TD_MAX_APPS to 24 and carries patch 0004"
EXTCTL-001: "Tang-Control's extended channel is legacy frame type 0x10: version, opcode, sequence, address, data, CRC-16; opcodes 0x00 capabilities, 0x01 read32, 0x02 write32, 0x03 set baud (2 or 5 Mbps, both ends switch only after the response), 0x04 block write"
EXTCTL-002: "Frame type 0x12 writes 1 to 64 consecutive 32-bit words and applies none of them unless CRC, version, opcode, count, length and alignment all validate; the reply is a 0x10 response with opcode 0x84 and the word count"
EXTCTL-003: "Frame type 0x11 is a stop-and-credit stream: flags start, data, end and cancel, at most 1024 data bytes per frame, and the FPGA acknowledges each frame with the next expected offset and receive credit"
EXTCTL-004: "Only the Phosphor core implements the extended protocol; nestang's iosys consumes an unknown frame type and ignores it, so caps, peek, poke and baud need a Phosphor core loaded"
EXTCTL-005: "Hold the shared link across a whole request and its response, not just the transmit bytes; protecting only the send lets another packet overtake the outstanding reply"
PHOS-001: "Phosphor: the core image sits at cores/console138k/phosphortang.bin and audio under music/; single files decode on the AE350 through Rockbox codecs, while playlists are WAV and FLAC only"
PHOS-002: "Playlists accept VLC-style .m3u and UTF-8 .m3u8: at most 255 tracks, 512-byte source lines, 255-byte resolved paths, paths relative to the playlist, and rejection of URLs, HLS, nested playlists, missing files and unsupported formats"
PHOS-003: "Track metadata prefers FLAC ALBUM, ALBUMARTIST (over ARTIST), ARTIST and TITLE comments, then WAV RIFF LIST/INFO IPRD, IART and INAM, then playlist-name and #EXTINF fallbacks; display text is UTF-8 reduced to the core's ASCII font, unsupported code points becoming one '?'"
PHOS-004: "FLAC is sent as fLaC with STREAMINFO marked as the last metadata block plus the unchanged frames, so large PICTURE or PADDING blocks do not delay the first frame; gapless handover needs core capability bit 7 and the player's draining state 7, queued up to one PCM FIFO (about 0.4 s) ahead"
PHOS-005: "Cover art is a baseline JPEG centre-fitted to 92x92 RGB332 on the BL616 and uploaded to an inactive FPGA bank before one atomic commit; the audible-stream register 0xa4 gates the display change"
PHOS-006: "The merged Phosphor core's FPGA player is pcm_sink, a raw-PCM sink with no WAV or FLAC parser; it takes its rate from the AE350's last play_rate, latched at stream start, so a file streamed straight to it plays its bytes as samples at that rate, and every file must go through the resident AE350 player"
PHOS-007: "A resident AE350 player hangs at the start of its first decode depending on its image layout: a null jump, RAM-bridge ERROR responses from address 0 and no return; the streamed player needs 16 bytes where an input would go (0 and 32 hang, 16 and 48 play), which Tang-Phosphor's Makefile now reserves; the cause is not found"
PHOS-008: "The qualified resident player is 863764 bytes, CRC-32 ef1502ed, built by make -C software/rbhost bench-universal BENCH_NAME=resident with ~/.cache/tangcore-dev/toolchain/bin (Xuantie GCC 10.2.0) on PATH; the image left in Tang-Phosphor's build/rbhost/bench was the 863748-byte 3d762d13 that hangs (PHOS-007), so a player is rebuilt and its CRC checked before use"
PHOS-009: "The merged core's pcm_sink has no stop: an AE350 restart (0x43f0) ends the decode and pause (0x78 bit 0) silences it, but the sink stays in its playing state, and the stopped track's samples (up to 2048 in the sink and 512 in the AE350 stream queue) stay queued ahead of the next START, so a sink kept paused never takes that START; underruns (0x6c) clear only with the core, 0x30 counts STARTs, and elapsed and duration (0x8c, 0x90) read 0"
PHOS-010: "The whole file is streamed to the AE350 before the first sample plays, about 3.7 s per MB (4,387,971 B in 16,064 ms), so a song loads silently for many seconds; files up to 5.8 MB play, and where the AE350's memory limits file size is not known"
PHOS-011: "Since Tang-Phosphor register ABI 1.8 (0x04 reads 0x00010008) cpu_mode is its own readable word at 0xa8; before it, it was bit 0 of the socket control word 0xc0, so selecting the AE350 released both PMOD sockets; ae350_play selects the CPU at 0xa8 on every play and refuses an older core"
PHOS-012: "Unqualified resident-player contract: a length-0 mailbox request is a question chosen by its offset, 0 SIZE, 1 NEXT (queued track's size, 0 when none, 0xffffffff STOP) and 2 POLL (1 when a stop is pending), each answered as a four-byte session least significant byte first; the player publishes RES1 (0x52455331) at 0x4040, tracks begun 0x4044, tracks finished 0x4048, last track's samples 0x404c and decode status 0x4050"
PHOS-013: "Lessons from the discarded resident gapless player experiment: detect residency by loader RUN plus the RES1 marker, number a track as tracks begun plus one and treat it as over when tracks finished reaches that number, stop softly through the mailbox with a halt fallback, re-take the mailbox baseline whenever the BL616 has not itself started the resident player, and settle PHOS-007 and the RAM bridge before qualifying a player that never returns"
PROV-001: "Lineage as the user states it: nand2mario's TangCore is the origin for Tang-Phosphor and Tang-PSX; Tang-Control is a fork of the same repo for peek/poke and the 1-wire and 2-wire debug arrangements; the family also uses a DDR3 IP block, TinyDesk, and CERN's colibri as a reference; the remembered memory module turned out to be nand2mario's JTAG bit-bang programmer, and Tang-PSX is being archived rather than deleted"
PROV-003: "colibri is CERN's vendor-independent, fully verified, open-source VHDL common library at gitlab.cern.ch/colibri/colibri, with an unofficial SystemVerilog port at github.com/kavierim/colibri-sv pinned to upstream 3fa78412; read the port when working in SystemVerilog since it ships an AGENTS.md and targets Verilator and free tooling, but treat the original as the authority; licensed CERN-OHL-W-2.0 (weakly reciprocal), not MIT, with no code copied here"
PROV-005: "TinyTang is MIT with thirteen Apache-2.0 files: nand2mario's JTAG programmer, and ten Phosphor transport files and two host tests written by this project's author in Tang-Control; it descends from nand2mario's TangCore firmware-bl616 through Tang-Control, a fork of it, and copies no other TangCore source; THIRD_PARTY.md must keep saying the UART protocol was read from GPL-3.0 nestang as a specification, not copied"
PROV-006: "The logo's wordmark is Amsterdam Tangram by Nick Curtis (c) 2002 under the 1001Fonts FFC licence: logos and commercial use allowed, no attribution required, but the font may not be modified or published, so only rendered images are committed, never the TTF or a webfont; tools/make_brand_pngs.py refuses to render without it installed"
PSX-001: "This board is GW5AST-138 revision C (package mark 2518CA0N), while the console138k core image it loads is built for revision B and works anyway"
PSX-002: "GW5AST-138: 138,240 LUTs, 139,095 registers, 340 BSRAM blocks of 18 Kbit, about 765 KB"
PSX-003: "50 MHz oscillator on FPGA pin V22; the BL616 control UART reaches the FPGA on V14 (FPGA RX) and U15 (FPGA TX), LVCMOS33 - the other end of the link PROT-003 describes from the BL616 side"
PSX-004: "Module connector U1201, 8-pin JST SH: 1 5V0 via diode (~4.4 V), 2 TMS T13, 3 TDO U13, 4 TCK V12, 5 TDI R13, 6 RX V14, 7 TX U15, 8 GND; the JTAG nets are shared with the BL616, so an external adapter must be released during a tangload, pins 6 and 7 stay unconnected, and pin 1 must not reach a 3.3 V adapter"
PSX-005: "Dock SDRAM is Winbond W9825G6KH-6, 32 MB x16 at 166 MHz, on connectors J9 and J10, separate from the SOM's 1 GiB x32 DDR3; neither is the BL616's memory, which is 320 KB of on-chip OCRAM (BL6-002)"
PSX-006: "A loaded core is indicated by active_core, the low byte of its CORE_ID (0x01 nestang, 0x50 Phosphor, 0x51 Gate 1), not by core_running, which reads no while a core answers; uploads are refused while a core runs; the link is 2 Mbaud with a 5 Mbaud fast mode and needs an iosys clock at least 8x the baud"
BLE-001: "The BL616's antenna pin runs through L9 (0 ohm) to U35, a U.FL jack marked ANT on the dock's underside, with no antenna from the factory; bare, the radio connects only close up with frequent HCI 0x3E failures; since 2026-10-10 a 2.4 GHz 6 dBi antenna is fitted on an RP-SMA pigtail, and a device that read -70 dBm bare reads -33 dBm"
BLE-002: "Scanning and connecting need the SDK's ble1m10s1bredr0 controller library (central, observer, 10 links); ble1m0s1bredr0 has neither role; Bluetooth costs 236,096 B of image, 32 KB of RAM the linker reserves and 52.6 KB of boot heap, and the controller cannot be shut down once started; the stack starts on first use or at boot when pairings are saved"
BLE-003: "Against the K950, bt_gatt_discover by service UUID (0x1812) and descriptor discovery by UUID (0x2902) found nothing, while unfiltered discovery found the same attributes; discover everything in range and filter in the callback"
BLE-004: "With BFLB_BLE_PATCH_NOTIFY_WRITE_CCC_RSP on, the SDK calls a subscription's notify callback with data NULL when the CCC write enabling it succeeds, the same signal gatt.h documents as the subscription being removed; a NULL report there is not an unsubscribe"
BLE-005: "Issuing many ATT requests at once from host callbacks blocks the host on ATT TX buffer allocation for ever; issue one request at a time, each from the previous one's completion (hid_setup_next() in tang_ble.c)"
BLE-006: "Logitech K950 in Bluetooth mode is HID over GATT on BLE: a random address that changes each time it enters pairing mode, Just Works pairing, boot protocol supported (Boot Keyboard Input value handle 0x23, CCC 0x24, Protocol Mode 0x4D) and the standard 8-byte boot report"
BLE-007: "Only Bluetooth LE HID over GATT devices can be used: the SDK's Classic profiles are A2DP, AVRCP, HFP hands-free, RFCOMM and SDP, with no HID, so a Classic-only device cannot connect; the Rii K06, recorded here as Classic-only, also has an LE mode that pairs and reports (BLE-019)"
BLE-008: "A BLE keyboard notifies only when its key state changes, with no heartbeat, so it counts as live while connected and is zeroed on disconnect; its reports bypass the core, so left-alt pointer mode is applied in firmware by tang_key_pointer()"
BLE-009: "Logitech M750 over BLE: random address that increases by one per pairing, Just Works, Boot Mouse Input at value handle 0x23 (CCC 0x24), Protocol Mode 0x35; its boot report is 4 bytes with the wheel in byte 3, and its 7-byte report-protocol report is 16-bit buttons, 12-bit X and Y packed in 3 bytes, wheel and pan"
BLE-010: "The SDK host keeps a bonded peer's GATT subscriptions on disconnect unless BT_GATT_SUBSCRIBE_FLAG_VOLATILE is set, and re-sends them on reconnect; reusing those params structs for a new subscription rewrites a node still in its list and returns -EALREADY"
BLE-011: "This SDK's config.h defines CONFIG_BT_WHITELIST, which compiles out bt_le_set_auto_conn and the host's reconnect-after-disconnect; reconnection is one whitelist initiator (bt_conn_create_auto_le) that connects the first whitelisted device to advertise and stops, cannot run beside an explicit scan or connect, and needs the whitelist unchanged while it runs"
BLE-012: "Pairings are kept on the SD card in /sd/root/ble/bonds.bin (keys unencrypted) and restored at boot; a failed first re-encryption (level 1, error 8, then HCI 0x3E) is retried by the next connection and must not drop the key; a device that forgot its key gives error 2, on which the key is dropped, or a silent 'requesting encryption' then 0x3E, which only forget clears"
BLE-014: "Starting the Bluetooth stack takes about 15.8 KB of heap and a connection about 700 B (heap_3, read with kfree_size(); no lowest-ever counter); with both devices connected about 64.7 KB stays free (largest block 40.5 KB) across cartridge loads and desktop sessions, and reconnects do not leak"
BLE-015: "Xbox Wireless Controller: BLE HID only, public address, PnP 045E:0B13; fast blink is pairing mode; pairs LE Secure Connections Just Works wanting the host's IdKey; prefers 7.5-15 ms interval; sends reports unsolicited from link start; HID service 0x0016-0x0023 (input 0x001E, CCC 0x001F); vendor service 00000001-5F60-4C4F-9C83-A7953298D40D; works on BlueZ"
BLE-016: "Xbox Wireless Controller input Report ID 1 is 16 bytes over GATT: four 16-bit axes 0-65535, Brake and Accelerator 10-bit 0-1023 padded to 16, a 4-bit hat padded to a byte, fifteen buttons padded to 16 and one Consumer bit; its 283-byte Report Map must be read with offsets, 22 bytes at a time"
BLE-017: "Xbox Wireless Controller on this host: closed as unsupported on this board. No report has ever arrived; with this board's host traffic matching BlueZ's packet for packet it still stops answering as pairing completes, and the newer controller library in Bouffalo SDK 2.3.36 behaves identically, so the fault is the BL616's binary controller library rather than the host, the SDK version or the radio path"
BLE-018: "2.3.36's bt_conn_unref ends with BT_ASSERT(old > 0) where the fork was only atomic_dec, and bt_conn_create_le() returns a caller reference only for a newly created connection; releasing one that was not taken asserts in recv_thread and resets the board"
BLE-019: "The Rii K06 over LE exposes boot keyboard and boot mouse inputs that never notify; its keyboard boot report arrives on report characteristic 0x001E and its touchpad's on 0x002C, so the combo slot routes boot formats by length: 8 bytes keyboard, 3 or 4 mouse"
BLE-020: "With ble1m2s1bredr1 and CONFIG_BT_BREDR the BL616 runs Classic inquiry: `btscan` found an 8BitDo pad in Switch mode as 'Pro Controller', class 002508, at -71 dBm, which no LE scan showed; there is no Classic HID host, so it cannot connect yet; the build is 1,074,784 bytes and leaves 42,828 bytes of heap before the radio"
BLE-021: "The Classic build connects the 8BitDo in Switch mode as a HID device with no HID host in the SDK: ACL link, SSP Just Works bonding, L2CAP PSM 0x11 and 0x13; it sends 13-byte 0x3F reports continuously (a1 3f, buttons, buttons, hat, four 16-bit sticks) and, woken, reconnects and opens both channels itself; a link the host made keeps bt_conn_create_br's reference, which the stack drops"
BLE-022: "Profiled on a PC with tools/bt_profile.py (docs/bt-profiles/): all pair with a NoInputNoOutput agent; Classic 8BitDo 057E:2009 fixed 0x3F, Wii U Pro and Wiimote 057E:0330 the Wii Remote protocol with extensions; LE Xbox 045E:0B13 16-byte HID report, M750 L and K950 not boot layout, K06 boot layout; Cube 2 speaker A2DP SBC only; the Wii U Pro pairs by legacy PIN, the host address lowest byte first"
BLE-023: "btpad is the Classic HID host (tang_btpad.c, default build): `btpad pair` pairs a Switch-mode pad by inquiry, its link key goes to /sd/root/ble/br_keys.bin and back into the host table at radio start, a woken pad reconnects by itself; the key must be read after Link Key Notification, not at pairing complete; the pad drives the console and desktop through the wired Wii Classic key map, a tap of home as LB, the left stick as pointer or history; every button reaches the game core as the 0x09 joystick frame; the desktop's Bluetooth window has Pad 1 and Pad 2 slots that pair, turn off or on, and forget through non-blocking jobs, the off flag kept in byte 3 of a key record; its map is the standard for every desktop pad, its stick handling shared as tang_pad_stick.c"
BLE-024: "bt_conn_auth_cb_register() returns -EINVAL for an auth table that sets pincode_entry without cancel, and a refused table leaves bt_auth NULL so every Classic PIN Code Request is answered negatively; adding cancel cannot change the IO capability, which reads the passkey callbacks alone"
BLE-025: "A whitelist reconnection's own reference (hid_by_conn) was never released, so each drop of a device that had reconnected by itself left its object disconnected with ref 1, and two filled the LE pool of 2 until a reboot ('could not start connection', no reports); released in hid_disconnected and the connect-failed path since entry 85"
TOOL-001: "On SDK 2.3.36 the CDC enumerates with no host stack at all: the OSAL comes from CONFIG_CHERRYUSB_OSAL (freertos whenever FREERTOS is on) and the device stack references none of it; CONFIG_NEWLIB stops enumeration"
TOOL-002: "The Gowin programmer's accepted IDCODEs: GW5A-25 0x0001281b, GW5AT-60 0x0001481b, GWAST-138 0x0001081b, GW5AT-138 0x0001181b, GW2A-18 0x0000081b"
TOOL-003: "Upstream Bouffalo SDK 2.3.36 (8a3df34c), the fork 7f44f9e kept for rollback; Xuantie V2.6.1 GCC 10.2.0 from Bouffalo's toolchain release archive (its old git repository was rewritten 2026-10-12), oss-cad-suite 20261008 and xPack GCC 15.2.0-1, all three pinned by archive digest in deps.conf; desktop.bin from yosys 0.69+260, nextpnr at 8be8657b and apicula at 04bc3c5, at the script's default seed 3; Gowin EDA 1.9.11.03 for comparison builds (the NES and menu cores it built were retired in core-log entry 25)"
TOOL-004: "A Gowin bitstream names its device: nestang's console138k project is GW5AST-138B, and build.tcl generates the project from the device name rather than checking one in"
TOOL-005: "The USB-enumeration bisection is kept as proj.min.conf, proj.nonewlib.conf and proj.rtos.conf plus ref/, selected by TINYTANG_MIN, TINYTANG_RTOS, TINYTANG_NONEWLIB, TINYTANG_REF and TINYTANG_USB_ONLY; the config files reproduce it only on the 7f44f9e fork"
TOOL-006: "tools/ holds tinytang_flash.py (reflash over CDC), tinytang_put.py (file onto the card), tinytang_run.py (run a shell command) and their shared guard tinytang_console.py, all needing pyserial, plus ble_trace_to_btsnoop.py for bletrace dumps (`bletrace clear` allocates the 16 KB buffer, `bletrace free` returns it); one command's console output is cut after about 4.5 KB, so long dumps are fetched in ranges"
TOOL-007: "ports/bl616/tang_jtag_programmer.c is nand2mario's Apache-2.0 Gowin GPIO JTAG programmer from Tang-Control's fpga/programmer.cpp, based on openFPGALoader, vendored unmodified apart from its include list"
TOOL-010: "A carried patch stops being recognised once a later cycle edits the lines it added: the reverse check wants those lines present verbatim and the forward check wants them absent, so scripts/apply-nestang-patches.sh presumed the series applied in a tree with local changes, and the guarantee was the fresh-clone reconstruction test rather than the applier's check; that series and applier were retired in core-log entry 25, and the rule holds for any applier that checks by reverse-applying"
TOOL-011: "The console's input is exclusive, so the host tools ask the board before sending: the probe ESC [ ? 7 7 n is taken out of the USB input by the firmware, unseen by the shell or the desktop, and answered ESC [ ? 7 7 ; 1 n at the shell prompt, 2 with the desktop running, and not at all while a command runs; tools/tinytang_console.py sends nothing unless the answer is 1; a raw upload into the desktop once wrecked the card's FAT (recover with fsck.vfat)"
TOOL-012: "One-wire debugging reaches the FPGA only: JTAG on FT2232 interface 0 (openFPGALoader -c ft2232; --detect reads 0x0001081b and changes nothing; an SRAM load must be .fs, not .bin) and the FPGA UART on interface 1 (/dev/ttyUSB1, 2 Mbaud, the same 0xAA frames as the BL616 link); no shell, desktop, boot script or TinyTang tool runs, and reaching it takes a cold power-up that also restarts the FPGA, so it cannot inspect a state reached under TinyDesk"
TOOL-013: "A core can be developed entirely over one-wire: SRAM-load its .fs over JTAG with Tang-Phosphor's scripts/flash-otg.sh (17 s for the merged Phosphor image), then identify, peek, poke and stream to it on /dev/ttyUSB1 at 2 Mbaud with tools/fpga_uart.py and scripts/play_stream.py; an MP3 played through the AE350 this way gave 441000 samples, 0 underruns, 44100 Hz"
TOOL-014: "A third debug path: a Raspberry Pi Pico 2 CMSIS-DAP probe (2e8a:000c) on the module's U1201 header is its own USB device on the host, set up and validated by the user; Tang-Phosphor's scripts/flash-pico.sh drives it with openFPGALoader -c cmsisdap at 2 MHz or less (a full .fs takes 10-20 min), its real use is GAO and independent JTAG checks, and it must be idle during a tangload"
TOOL-015: "With FF_FS_REENTRANT 1 the SDK's FatFS R0.15 takes a FreeRTOS mutex (xSemaphoreTake with FF_FS_TIMEOUT ticks) on entry to every file call and gives it on exit, and FreeRTOS forbids API calls inside taskENTER_CRITICAL, so no f_* call may run inside a critical section; the JTAG programmer's did and failed tangload under TinyDesk"
TOOL-016: "Linked out of the SDK under their own licences: FreeRTOS V10.4.6 (MIT, (C) 2021 Amazon.com), CherryUSB (Apache-2.0), FatFs R0.15 w/patch3 (ChaN), and the Bluetooth stack: the Zephyr-derived host (Apache-2.0; Intel, Nordic, Wind River, Oticon, Chettimada), TinyCrypt (BSD-3-Clause, Intel 2017), micro-ecc (BSD-2-Clause, Kenneth MacKay 2014) and ctr_prng (BSD-2-Clause, Chris Morrison 2016), whose binary-form notices are reproduced in LICENSES/, plus the binary-only RivieraWaves-based controller and PHY libraries under the SDK's Apache-2.0 alone; LVGL, TJpgDec, mbedTLS, littlefs and the codecs are not linked"
TOOL-017: "Open-flow HDMI works: the apicula fork at 1c2b6cb+ writes the OSER10 aux half, HWL, lane-0 FCLKSEL0/3 and ODDR LSROMUX_0 like Gowin, and at 93761f4+ its io2hclk map splits each long side at the block midpoint as the vendor does, so the build adds no fuses; the clock network was never the fault. A timing-clean placement can still load with a dead clk (desktop ABI 1.2 seeds 6 and 16, whose clk took SPINE17 <- CBRIDGEOUT_TOP2, both taken to the board), so a changed netlist needs a seed sweep and a board test, and step 2d refuses a clk route through SPINE17; seed 3 of desktop ABI 1.5 (bff603129045) is the build of record"
TOOL-018: "The `help` command list renders each line as printf(\"  %-10s %s\\n\", name, help), so a command's help text must fit TERMINAL_COLS - 13 characters -- 67 at the 80 columns the USB console and the desktop terminal use -- and tools/check_help_width.py gates it, reading the registered tables in ports/ and both vendored projects and failing with every overflowing entry named"
TOOL-019: "tang_key.c translates the Bluetooth keyboard's HID usages into the ANSI bytes TinyDesk's input parser decodes (ports/bl616/tang_key.c): F1-F11, usages 0x3a-0x44, are sent as ESC [ 11~ through ESC [ 23~, which input.c's tilde_key() maps to TD_KEY_F1-F11, while F12 (usage 0x45) is TANG_KEY_USAGE_TOGGLE -- reserved for the desktop/core screen swap and skipped before translation, so no layer ever sees it -- and the arrow and editing keys already used the same CSI forms"
TOOL-020: "Output printed before tangload has no raster to appear on, because the board draws nothing until a core is programmed, and osd desk on mirrors the console from that point forward rather than replaying it, so boot narration the user must read has to come after the core is loaded -- a line placed before tangload is reachable only by someone already attached to the USB console"
TOOL-021: "On the GW5AST-138C, SPINE17-21 and SPINE23 clock only while select ports in the logic tiles at rows 27/81, columns 92-94 hold VSS: the vendor ties SPINE19's (27,94)/(81,94) CLK0 and CLK1 to VSS, apicula asked for VCC, which the .fse cannot express, and the placer put logic there, so every open-flow clk through those spines was dead until apicula 04bc3c5 and nextpnr 8be8657b; an open-flow core with clk on SPINE18 now runs"
TOOL-022: "The desktop core's source list lives in both fpga/desktop/build.tcl and tools/desktop_open/synth.ys, so a new .sv must be added to each; missing from synth.ys fails loudly with unknown module, missing from build.tcl breaks only the Gowin path"
TOOL-027: "test_btpad_host.sh runs tang_btpad.c against a fake stack that counts references as the SDK does; tools/build_both.sh builds the Classic and LE-only firmware and fails on a misplaced host or a warning; run_all.sh --quick skips the nine slow tests unless their sources differ from upstream, 23 s against 462 s"
TOOL-028: "On the FT2232 debug bridge the UART stops delivering bytes after roughly every other flash while JTAG keeps working, and unplugging and replugging the MCU cable restores it"
WII-001: "A Wii extension controller at 0x52 on the extension bus, 400 kHz, is woken by writing 0x55 to register 0xF0 and 0x00 to 0xFB, which also disables encryption; until then its data reads return 0xff, as this nunchuck's first read did"
WII-002: "The nunchuck's six bytes at 0x00 are stick X, stick Y, accelerometer X/Y/Z and a last byte whose bits 0 and 1 are Z and C, active low; measured on this part, center 123/131 with 98 counts of travel each way and Y growing upward"
WII-003: "A Classic Controller identifies as 00 00 A4 20 01 01 with data format 0x01 at 0xFE, packs a 6-bit left stick into bits 5:0 of bytes 0 and 1 with the right stick in bits 7:6, and holds 15 buttons in bytes 4 and 5, so it is not a nunchuck report; measured here at 32/32 left and 16/16 right with both X axes growing to the right, A on byte 5 bit 4 and B on bit 6, and L and R on byte 4 bits 5 and 1; in format 3 its sticks are 8-bit, measured at rest 128/128 and 130/133 with about 100 counts of travel, and drive the pointer and wheel as the 8BitDo's do; under a game core that holds the bus it is read from the core's 0x21 report instead"
WII-004: "An 8BitDo receiver for the NES/SNES Classic identifies as a Classic at 0x52 but sends a fixed 84 86 86 86 00 00 in data format 1; after the host writes 0x03 to 0xFE it reports eight bytes with four centred 8-bit axes and working buttons, which is why TinyNES selects format 3"
KIWI-001: "A ZIM is an 80-byte header, MIME list, three 8-byte pointer tables and clusters of about 1 MB compressed as none (1), XZ (4) or Zstandard (5); one cluster's window is ~1 MB against 320 KB of OCRAM, so the board converts packs on a host and never opens a .zim"
KIWI-002: "libzim writes most redirects as text/html meta-refresh pages (1,221 of 1,323 HTML entries in wikipedia_en_100); the converter reads the refresh target and re-points the redirect's title at the target's body"
KIWI-003: "Kiwix's 2026-10-28 English Wikipedia listing: all_maxi 119 GB, all_nopic 49 GB, all_mini 13 GB, top_nopic 2.6 GB, top_mini 283 MB, en-simple_all_nopic 1.0 GB; a nopic archive converts to about half its size in text"
KIWI-004: "The card is FAT32, which caps a file at 4 GiB, so a pack writes bodies into wiki.000, wiki.001 ... cut at 3 GiB with each article wholly inside one chunk, and keeps one wiki.idx of 80-byte records"
KIWI-005: "Kiwix's Project Gutenberg archives wrap each book in a 206 GB web application: the full text is a text/html entry beside an EPUB and a cover page, so the converter can read books but must skip the cover entries and a novel needs a far larger article cap than 256 KB"
KIWI-006: "zimgit, PhET and TED archives are applications rather than articles: the two zimgit packs inspected hold 366 SVG, 212 JavaScript, 167 JSON and 15 WebAssembly entries with PDFs and exactly two empty-titled HTML shells, so no text reaches this reader"
```

---

## 5. Records

Records are grouped in the order of the topic catalog, and numbered within each topic.

```yaml
- record_id: DEV-001
  kind: DEVICE
  topic_id: DEV
  title: "The board's FPGA is a GW5AST-138, identified by JTAG IDCODE 0x0001081b"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The Tang Console 138K carries a GW5AST-138. Its JTAG IDCODE is 0x0001081b, and the acknowledged IDCODE constant for that part is IDCODE_GWAST_138."
  consequence: "Any bitstream loaded by tangload must be built for GW5AST-138B. The programmer checks the detected IDCODE against its table of known parts, and every load here reports ID=0001081b."
  sources:
    - "Tang-Control, fpga/programmer.cpp: #define IDCODE_GWAST_138 0x0001081b (local checkout, /run/media/vash/GIT/Tang-Control)"
    - "Tang-Control, fpga/programmer.cpp: the accepted-IDCODE test in fpga_program()"
  verification: "Reported by the programmer on every tangload run against this board, for example 'Writing 4593044 bytes...ID=0001081b'. Consistent across the whole session."

- record_id: DEV-002
  kind: DEVICE
  topic_id: DEV
  title: "cores/console138k/nestang.bin is nand2mario's generated console138k artifact"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The NES core on the card is 4,593,044 bytes with MD5 808b1f14b19d2d2db670ba95b8fa9ebf, byte-identical to the artifact produced by the nestang tree's console138k target. The place-and-route report for that build names GW5AST-138, device version B, part GW5AST-LV138PG484AC1/I0. The console60k image is 2,321,194 bytes."
  consequence: "The image is the right one for this board; there is no 60K/138K ambiguity to resolve. Note that the 138K project is generated from the device name by build.tcl rather than checked in as a .gprj, so searching for a project file will not find it."
  sources:
    - "nestang, impl/gwsynthesis/nestang_console138k_ds2.prj: Device id GW5AST-138B, partNumber GW5AST-LV138PG484AC1/I0 (local checkout /run/media/vash/GIT/tangcore/nestang)"
    - "nestang, impl/pnr/nestang_console138k_ds2.rpt.txt: Device GW5AST-138, Device Version B"
    - "nestang, build.tcl console138k branch: set_device GW5AST-LV138PG484AC1/I0 -device_version B, plus src/boards/console138k.v"
    - "nestang commit 976c326 'add console 138k build files', 2025-03-29"
  verification: "MD5 of the card's image compared against the built artifact; sizes compared against the console60k image. The card's copy is dated 2025-05-02, matching the TangCore 0.9 release the card was built from."

- record_id: DEV-004
  kind: DEVICE
  topic_id: DEV
  title: "A core bitstream can carry AE350 RISC-V software, and tangload is how it reaches the board"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "The GW5AST contains an AE350 hard RISC-V core, and a design may run software on it. That software is not a separate artifact at load time: it is compiled, written to a hex file, and read into a boot ROM inside the design with $readmemh, so it is synthesised into the bitstream and travels with it. Tang-Phosphor's AE350 images are built that way - scripts/build-ae350-ddr3.sh builds the boot ROM from software/ae350 alongside the gateware, and src/ae350/ae350_boot_rom.sv takes its INIT_FILE as ae350_boot.hex and fills the ROM from it at elaboration."
  consequence: "Deploying a core is therefore also how AE350 software reaches this board, and this project does run it: phosphortang.bin decodes audio on the AE350 (PHOS-001), so its RISC-V program arrived here inside that image by way of tangload. The boundary that matters is worth stating because it is easy to state wrongly in either direction - this firmware loads whole bitstreams and never loads AE350 code as an artifact of its own, yet the RISC-V code it runs is there because of what it loads. A description that omits the AE350 understates what the board is doing; one that says the firmware loads AE350 code implies a load path that does not exist."
  sources:
    - "Tang-Phosphor, src/ae350/ae350_boot_rom.sv: the INIT_FILE parameter defaulting to 'ae350_boot.hex' and the initial $readmemh(INIT_FILE, rom) that fills the ROM"
    - "Tang-Phosphor, scripts/build-ae350-ddr3.sh: 'Build the AE350 + DDR3 image: the boot ROM (software/ae350), the Gowin DDR3 IP ...'"
    - "Tang-Phosphor, src/ae350/ae350_subsystem.sv: the ae350_boot_rom instantiation"
  verification: "Read from Tang-Phosphor's AE350 design this session: the ROM init file, the $readmemh, and the build script that produces it. Not exercised on this bench, and no AE350 software was built here."

- record_id: DEV-005
  kind: DEVICE
  topic_id: DEV
  title: "The menu core is the console138k core with the NES machine not instantiated"
  status: VERIFIED
  verified_date: 2026-10-04
  statement: "third_party/patches/menu/0001-menu-core.patch builds the console138k bitstream with nestang's NES machine left out. The board file src/boards/console138k_menu.v defines MENU_CORE, build.tcl takes a third `menu` argument to select that board file and a second SDC, and nestang_top.sv carries its NES cluster -- the NES instance, sdram_nes, GameLoader, the autofire/joypad shift registers and the clkref/reset block -- inside `ifndef MENU_CORE`, with the four signals the survivors read (color, scanline, cycle, sample, all consumed by nes2hdmi) tied off in the else. iosys_bl616, both textdisp layers, nes2hdmi and the keyboard link are unchanged. The result answers CORE_ID 1, the same value the patched NES core answers, so the fpga probe reports one for both and cannot tell them apart."
  consequence: "Retired with its patch and build script in core-log entry 25: the desktop core (fpga/desktop/) is now the host TinyDesk sits on, and git history keeps the patch. It existed so TinyDesk had a host of its own rather than riding on an emulator. It builds to impl/pnr/nestang_console138k_ds2_menu.bin. Its logic is roughly a fifth of the patched NES core's (2781 LUT against about 12400, BSRAM 13 of 340 against 43) but its bitstream is only about 2.5 percent smaller, because Gowin frames and routing rather than logic dominate the image -- so it is a much smaller design, not a meaningfully faster tangload. The NES core is untouched: the same series with the menu patch present still builds nestang_console138k_ds2.bin byte-for-byte."
  sources:
    - "This project's third_party/patches/menu/0001-menu-core.patch, third_party/patches/menu/README.md and tools/build_menu_core.sh"
    - "src/nestang_top.sv and build.tcl as the menu patch leaves them"
  verification: "Built with Gowin 1.9.11.03 for console138k: timing met, worst setup +3.443 ns and worst hold +0.144 ns. A fresh clone at the pinned commit, the common series, then the menu patch reproduces the working tree byte-for-byte. On this board tangload loaded it, fpga reported 'core 1 answering on UART1 at 2000000 baud', and osd desk on followed by desktop brought TinyDesk up with no emulator instantiated."

- record_id: DEV-006
  kind: DEVICE
  topic_id: DEV
  title: "The FPGA comes up running a stock core of its own at power-up, not empty"
  status: INFERRED
  verified_date: 2026-10-04
  statement: "With /root/scripts/boot.tdsh absent, so that nothing ran tangload after power-up, the board's FPGA was already running a core 80 seconds into uptime: fpga reported 'core 0 answering on UART1 at 2000000 baud', where every core this project builds answers 1, the desk layer was off, and the HDMI output showed a TangCore splash on more than one monitor and capture device. The same core-0 answer was seen once before, on 2026-10-04 in core-log cycle 12, with boot.tdsh renamed away. The FPGA therefore configures itself at power-up from configuration storage of its own, with a stock TangCore image, before the BL616 programs anything over JTAG."
  consequence: "The fabric is not empty at power-up; it looked empty only because boot.tdsh's tangload replaces the stock core within seconds, before most displays have locked. tangload programs SRAM and leaves that storage alone, which is why the stock core returns on every power cycle, and this project's cores live on the card, so every boot still reloads one: a cartridge is three commands in order, tangload to put the core in, fpga to confirm it answers, and nesload to stream the ROM. A core answering 0 is the sign that the boot chain did not run, which is how a missing /root/scripts/boot.tdsh shows up; restoring it is a tangput of scripts/boot.tdsh (TDESK-011 records how the desktop's Files app can delete it in two keystrokes). Core ID 0 is not in TangCore's core table (TCTL-006); DEV-007 identifies the stored image as most likely the factory splash core."
  sources:
    - "This board's console on 2026-10-04: fpga reporting core 0 with no tangload since power-up, and osd desk status reporting the layer off"
    - "The user's report of a TangCore splash at boot on several displays while boot.tdsh was missing"
    - "core-log cycle 12: the first core-0 observation"
    - "ports/bl616/tdsh_tang_flash.c: tangload calls fpga_program(), which loads SRAM ('Load SRAM' in its output)"
  verification: "Observed twice on this board, both times with boot.tdsh absent; restoring boot.tdsh returns the board to core 1 at boot. The mechanism -- which storage and by what configuration mode the FPGA loads at power-up -- is inferred from that behaviour and not traced to a schematic or a Gowin document, which is why this is INFERRED rather than VERIFIED. Revised 2026-10-11 (core-log entry 10): folded in the three-command cartridge sequence from the retired DEV-003, whose claim that the fabric comes up empty this record corrects. Revised 2026-10-13 (core-log entry 47): the card's folders moved under the shell's home, /root (cores, scripts, music, ae350, ble and demos, with ROMs in /root/data/nes), and the firmware's paths followed; the paths above are the new ones."

- record_id: DEV-007
  kind: BOARD
  topic_id: DEV
  title: "What the FPGA's configuration flash holds"
  status: VERIFIED
  verified_date: 2026-10-06
  statement: "Read back in one-wire mode with openFPGALoader 0.13.1 (-c ft2232 --detect -f, then --dump-flash --file-size 16777216), the FPGA's configuration flash is a 16 MB SPI part with JEDEC ID 0b 40 18 (XTX, 128 Mbit) and no block protection. It holds exactly one image, at offset 0: 1,084,246 bytes (MD5 d298b31689d1c4927b2f4b4cd49d7629) carrying the same Gowin preamble and device ID 0x0001081b as this project's cores, stored in the same byte order; everything above 0x109000 is erased. At about a quarter of an uncompressed GW5AST-138 core's size it is a compressed bitstream, and it matches none of the seven console138k cores in the TangCore 0.9 release, whole or block by block. Bitstreams carry no readable text, so the 'TangCore' the splash draws is not findable in it. Reaching the flash erased the FPGA's SRAM; the flash itself was only read."
  consequence: "This is the splash core DEV-006 saw at power-up. TangCore 0.9's installation (its flash_console138k.ini) writes only the BL616, at 0x0 and 0x40000, and TangCore's firmware has no code that writes the FPGA's flash, and the user does not recall writing it, so it was most likely programmed at the factory; a published Sipeed factory image or a word from Sipeed or nand2mario would settle it. TinyTang never writes this flash, so the splash returns at every power-up and in one-wire mode, which README fact 14 now says. The dump is kept with the BL616 backup (FLS-004)."
  sources:
    - "openFPGALoader 0.13.1 detect and dump on this board, 2026-10-06"
    - "TangCore 0.9 release (tangcore-0.9 (1).zip on the user's Desktop): cores/console138k/*.bin, firmware-bl616/flash_console138k.ini, installation.pdf"
    - "Tang-Control (a fork of TangCore's firmware-bl616): no FPGA-flash write path in fpga/, core/ or main.cpp"
  verification: "Dump and comparisons made on 2026-10-06 (core-log entry 39)."

- record_id: BRD-001
  kind: BOARD
  topic_id: BRD
  title: "BL616 to FPGA JTAG pins are GPIO 0 through 3"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The board's JTAG link from the BL616 to the FPGA uses TMS = GPIO 0, TCK = GPIO 1, TDO = GPIO 2, TDI = GPIO 3."
  consequence: "ports/bl616/tang_jtag_glue.h defines these four, and the vendored Gowin programmer drives them for its fast bit-bang path. Every core load depends on this mapping."
  sources:
    - "Tang-Control, utils/init.cpp: the GPIO_HIGH_Z register writes annotated reg_gpio_tms/tck/tdo/tdi"
    - "This project's ports/bl616/tang_jtag_glue.h, reproduced from the working build's preprocessed source"
  verification: "tangload programs the FPGA successfully and repeatedly on this board."

- record_id: BRD-002
  kind: BOARD
  topic_id: BRD
  title: "GPIO 16 switches the SD card between the FPGA and the BL616; the BL616 has it while the pin is high"
  status: VERIFIED
  verified_date: 2026-12-23
  statement: "The card does not mount from the BL616 unless GPIO 16 is driven high; without it f_mount returns FR_NOT_READY (3), and the SDK's dev-board SD init does not touch that pin. The schematic shows why: the slot's CLK, CMD and D0 to D3 go to two CH445P analogue switches, U16 and U17, with side S1 (SDIO_CARD1) routed to the FPGA module and side S2 (SDIO_CARD2) to the BL616, both selected by TF_SDIO_SEL, which is GPIO 16 with a 10 kOhm pull-down. The slot's VDD is on +3V3 directly, so its power is not switched. The FPGA balls named are CLK V15, CMD Y16, D0 AA15, D1 AB15, D2 W14, D3 W15 and card detect Y13."
  consequence: "ports/bl616/tdsh_fs_bl616.c drives GPIO 16 before mounting; sdh_power_enable(), whose name and comment predate this reading, takes the card for the BL616 rather than powering it. While TinyTang runs the card is the BL616's, and a core that wanted the card itself would need TinyTang to unmount it and drop GPIO 16 first."
  sources:
    - "Tang-Control, utils/init.cpp: 'Set GPIO 1 (physical pin 15) to high to enable SDMMC' followed by bflb_gpio_set(gpio_dev, GPIO_PIN_16)"
    - "Sipeed Tang Console schematic Tang_Mega_138K_Console_32001C__Schematics.pdf, Rev 1.3, sheets SDIO_CARD, USB_JTAG and SOM_BTB2, https://dl.sipeed.com/fileList/TANG/Console/02_Schematic/Tang_Mega_138K_Console_32001C__Schematics.pdf"
  verification: "Measured on this board: FRESULT 3 before, 0 after. The shell reads and writes the card. The switch and the FPGA side are read from the schematic; the FPGA side has not been exercised. Revised 2026-12-23 (core-log entry 93): the record said GPIO 16 gated the card's power."

- record_id: BRD-003
  kind: BOARD
  topic_id: BRD
  title: "The two USB-A controller ports are FPGA pins, not BL616 pins, and only one is connected on a stock dock"
  status: VERIFIED
  verified_date: 2026-10-23
  statement: "The Tang Console's USB-A ports reach the FPGA with no PHY or transceiver, all IO_TYPE=LVCMOS33: nestang names usb1_dp H13 and usb1_dn G13, usb2_dp M15 and usb2_dn M16. On a stock dock only the H13/G13 pair is connected: the dock schematic shows USB_A2, the populated port, on R59/R60 to H13/G13, and USB_A1 on R55/R56 to M15/M16 with those two 0R links not fitted. Each pair has a 15 kOhm pull-down to ground on the dock (R129/R130 for H13/G13) and passes through SW4, which selects the FPGA or the BL616 debugger."
  consequence: "Nothing the BL616's firmware does can change those ports; they are driven by the FPGA design loaded into the fabric. TinyNES and TinyGBC use the H13/G13 pair as their first Wii controller bus, D+ (H13) as SDA and D- (G13) as SCL with the FPGA's pull-ups on, and since desktop ABI 1.5 the desktop core uses it the same way as its I2C bus (BRD-011); a pair with nothing powered on it reads low on both lines because of the pull-downs. Until desktop ABI 1.5 the desktop core used these pins for its keyboard-link receivers."
  sources:
    - "nestang, src/boards/console.cst: 'USB1 and USB2 (usb1 is on the left)' with the four IO_LOC/IO_PORT lines"
    - "TinyNES, .ai/core-reference.md record BRD-003 at b5e1899, and through it TinyGBC's record BRD-003 at 9a5701f, revised from the dock schematic (PERIPHERALS, pages 7 and 9)"
    - "This project's fpga/desktop/desktop.cst (usb_sda H13, usb_scl G13)"
  verification: "Read from the constraint file and the instantiation, and consistent with the observed behaviour of the ports under nestang. Revised 2026-10-23 (core-log entry 23): the populated port, the unfitted links, the pull-downs and SW4 are carried from TinyNES's record, which carries them from TinyGBC's reading of the dock schematic; on this board the desktop core reached the DS3231 and a Wii Classic Controller on H13/G13, the only pair in use."

- record_id: BRD-004
  kind: BOARD
  topic_id: BRD
  title: "The onboard debug bridge is a SIPEED FT2232, a separate USB path"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The board carries an onboard debug bridge enumerating as 0403:6010 FT2232C/D/H Dual UART/FIFO, manufacturer SIPEED, product 'USB Debugger', two vendor-class interfaces. It is a distinct USB device from the BL616's CDC, and it appears on the host only when the host is connected to that path."
  consequence: "Its presence in lsusb and the absence of ffff:5454 is the signature of the host being on the debug path rather than the BL616's OTG connector, which is a useful diagnostic when the console is unexpectedly missing."
  sources:
    - "Observed in lsusb on this workstation: 'Bus 001 Device NNN: ID 0403:6010 Future Technology Devices International, Ltd FT2232C/D/H Dual UART/FIFO IC', with sysfs manufacturer SIPEED and product USB Debugger"
  verification: "Seen directly during a port-mode change that removed the BL616 from the bus."

- record_id: BRD-005
  kind: BOARD
  topic_id: BRD
  title: "The board has two power inputs and runs on either"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "The Tang Console has a dedicated USB power input in addition to the OTG connector, and the board runs from either supply. The user's power-cycle procedure is to unplug both and restore power first, then the OTG cable."
  consequence: "Host mode on the OTG connector would not need to power the board, and the power cycle needed after a tangflash is a physical one rather than a reset. Playback of this fact should not be assumed beyond that."
  sources:
    - "User report, 2026-10-03: 'my tang has both the power and otg USB cable plugged in. they both supply power and the tang can run on either'"
  verification: "Not instrumented. Consistent with the board surviving removals and reinsertions of the OTG cable with the console session intact, but the power routing was not measured."

- record_id: BRD-006
  kind: BOARD
  topic_id: BRD
  title: "One-wire or two-wire is chosen at a cold power-up by which input powers the board"
  status: INFERRED
  verified_date: 2026-10-05
  statement: "The two modes TCTL-005 names are two different programs on the BL616, and only one runs at a time. A cold power-up with the dedicated power input connected, with or without the OTG cable, runs this project's firmware, and the host sees the TinyTang CDC (ffff:5454). A cold power-up with the OTG cable alone comes up instead as SIPEED's 'USB Debugger' FT2232 (0403:6010, serial 2025041420), with interface 0 as /dev/ttyUSB0 and interface 1 as /dev/ttyUSB1, and the CDC absent. Removing the power cable from a board already running TinyTang changes nothing: the OTG cable keeps it powered (BRD-005), the CDC stays enumerated under the same device number, and the console keeps answering. The same FT2232 is what a soft reset reaches after tangflash (FLS-002). With the board powered through the OTG cable and that cable's conductors switched on the bench, which of the two appears also depends on the order the conductors are made at the cold start: all four at once gives the FT2232, while VBUS and GND first and the data pair attached after the boot give the CDC (USB-009)."
  consequence: "Switching between the modes is a full power cycle -- both cables out, then the power input for two-wire or the OTG cable alone for one-wire -- and it restarts the FPGA as well as the BL616, so the FPGA comes back on the core it loads by itself (DEV-006) whichever mode follows. In one-wire nothing of TinyTang runs: no shell, no boot.tdsh, so no menu core, no desktop layer, no desktop, no keyboard handling and no F12, and HDMI shows the TangCore splash. Which signal the vendor loader reads to make the choice is not known; the power input's VBUS is the obvious candidate and has not been tested. The bench result above takes VBUS-presence off the table as the whole answer, since both modes were reached with the same supply; a race between the FT2232 and the BL616 for the port, decided by whether the data pair is present when each comes up, is the lead and is not established."
  sources:
    - "Observed on this board, 2026-10-05: lsusb and udevadm on the host after each change; the TinyTang status probe (TOOL-011) before and after the power cable was removed"
    - "Observed on this board, 2026-10-29: host USB traces during relay-sequenced cold starts (USB-009)"
    - "TCTL-005: Tang-Control's names for the modes"
  verification: "Each path observed once on 2026-10-05: power cable removed while running (CDC stayed as device 36, probe answered 1); cold start on the OTG cable alone (FT2232 enumerated, CDC absent, user saw the TangCore splash); cold start with both cables (CDC back as device 38, probe answered 1). Two-wire cold starts with both cables have come back as TinyTang throughout this project. Inferred rather than verified because the selection mechanism has no source and each one-wire start was seen once. Revised 2026-10-29 (core-log entry 78): with the board powered through the switched OTG cable, `0000` then `1111` produced the FT2232 and `0000` then `1001` then `1111` produced the CDC, each direction run twice on the same host port, so which input supplies the board is not the only selector; the mechanism stays inferred."

- record_id: BRD-007
  kind: BOARD
  topic_id: BRD
  title: "One-wire and two-wire are exclusive; they cannot be made to work together"
  status: INFERRED
  verified_date: 2026-10-05
  statement: "By the user's account, the Tang Console's modules are powered from one input or the other and never from both at once, so the board is in exactly one of the two modes BRD-006 describes, and combining them -- the CDC console and the FT2232 debugger at the same time -- is a power-delivery limit rather than a firmware one. The user recalls trying at length in the earlier projects to make one-wire and two-wire work together, without success."
  consequence: "Do not spend a cycle trying to run TinyTang and the FT2232 debugger together, or to reach the FPGA's JTAG or UART from the host while TinyTang runs. Pick the mode for the job: two-wire for anything involving TinyTang, TinyDesk or the card; one-wire for a core on its own (TOOL-013)."
  sources:
    - "User statement, 2026-10-05: 'we spend a lot of time trying to figure out how to get 1 and 2 wire to work together already. its a no go. Its a power deliver issue if i recall ... the actually devices/modules are powered 1 or the other, not both.'"
  verification: "Not instrumented, and no written record was found: Tang-Control's README and .ai files, Tang-Phosphor's and Tang-PSX's core-reference.md and core-log.md were searched for the power finding on 2026-10-05 and hold nothing on it. Consistent with BRD-006, where every observed state was one mode or the other."

- record_id: BRD-008
  kind: BOARD
  topic_id: BRD
  title: "The 40-pin headers are SDRAM connectors, not Raspberry Pi headers"
  status: SOURCED
  verified_date: 2026-10-06
  statement: "The Tang Console dock carries two 2x20 2.54 mm headers, one on each long edge. The schematic (docs/Tang_Mega_138K_Console_32001C__Schematics.pdf, sheet FPGA_EXT_CONN, Rev 1.3) names them J9 'SDRAM0 CONN.' and J10 'SDRAM1 CONN.' (with a note that the second can carry a GBA cartridge for a gamepad application): MiSTer-style SDRAM-module connectors whose pins 1-10, 13-28 and 31-40 go straight to FPGA I/O (SDRAM data, address and control, with two extra I/O on 29 and 30), with +5 V on pin 11 and ground on pin 12. A Raspberry Pi header instead has +5 V on pins 2 and 4, +3.3 V on 1 and 17, and ground on 6, 9, 14, 20, 25, 30, 34 and 39. One header holds the SDRAM module; the other is free."
  consequence: "A Raspberry Pi HAT fits the free header mechanically but must not be fitted to it: the HAT would take its supplies from FPGA I/O pins, its ground plane would short eight FPGA signals together, and the dock's +5 V on pin 11 would land on a HAT signal line, which on PiTFT HATs is a button that would then short 5 V to ground. A HAT can be used only through a pin-remapping adapter. The free header is otherwise usable as general FPGA I/O, with 5 V and ground on pins 11 and 12, provided the loaded core does not also claim those pins for SDRAM. This came up with the Adafruit 2.2-inch PiTFT HAT (ILI9340, SPI, 320x240), which the user decided not to pursue with an adapter; the dock's 40-pin FPC parallel RGB LCD connector (sheet LCD_DPI_24BIT) is the intended display path and has not been set up."
  sources:
    - "Sipeed schematic, sheet FPGA_EXT_CONN: J9 and J10, SMD_PIN_2x20_2.54mm (that sheet was `docs/Tang_Mega_138K_Console_32001C__Schematics.pdf`, removed from this repository on 2026-10-10; obtain a copy from Sipeed's share)"
    - "this project's own photograph of the dock's front edge, which showed the two headers (`images/circuit_boards/dock_front.jpg`, removed from this repository on 2026-10-10)"
    - "Adafruit, 2.2-inch PiTFT HAT guide: ILI9340 over the Pi's SPI with GPIO 25 and four buttons"
  verification: "Read from the schematic text and the board photograph on 2026-10-06; nothing was fitted or measured (core-log entry 41). The HAT's own pin assignments beyond those Adafruit's guide states were not checked against its schematic."

- record_id: BRD-009
  kind: BOARD
  topic_id: BRD
  title: "The BL616 has a BOOT button for its ROM bootloader, inside the case"
  status: VERIFIED
  verified_date: 2026-11-16
  statement: "The board's BL616 has a BOOT button that puts it into its ROM bootloader at power-up; it is reached by taking the console apart. Held at power-up, the BL616 presents its own USB CDC, 349b:6160 'Bouffalo CDC DEMO', on /dev/ttyACM0, with no FT2232 and no sudo needed. Bouffalo's BLFlashCommand (tools/bflb_tools/bouffalo_flash_cube in the SDK) then reads and writes any flash range: --read or --write with --start, --len and --file, after the --interface=uart --baudrate --port --chipname arguments the SDK's own flash rule passes (tools/bflb_tools/project_flash.build, BAUDRATE 2000000 by default). The SDK's standard make flash writes a complete image from 0x0, where Sipeed's loader lives (FLS-004)."
  consequence: "This is both the first install of TinyTang and the recovery path if a firmware image stops the board before its USB console comes up, so that tinytang_flash.py has nothing to talk to. Either writes only the application, the same image tinytang_flash.py installs, at 0x40000 with BLFlashCommand --flash --write --start --len --file (--len in hex), and never uses make flash, which would replace Sipeed's loader and with it the one-wire and two-wire choice and the FT2232 debugger (BRD-006, FLS-004); the README's quick start gives that form. The full-flash backup of FLS-004 restores everything if the loader is ever damaged."
  sources:
    - "The user's account, 2026-10-11: the BOOT button exists, is inside the case, and was used to write firmware before"
    - "Bouffalo SDK tools/bflb_tools/bouffalo_flash_cube/BLFlashCommand-ubuntu --help (read, write, start, len, file); tools/bflb_tools/project_flash.build command_flash"
    - "core-log entries 22 to 25: ROM bootloader enumeration as 349b:6160, a 4 KiB --read at 0x40000 recorded as Tang-Console-138K-backups/rom_read_20261011_0x40000_len0x1000.bin, and --write of the application at 0x40000 verified by the device's SHA-256"
  verification: "Not exercised when first written: the user declined a recovery test as unnecessary, the console being awkward to open (core-log entry 21). Revised 2026-10-14 (core-log entry 63): status raised to VERIFIED, since core-log entries 22 to 25 used the path repeatedly on 2026-10-11 -- with BOOT held the BL616 enumerated as 349b:6160 on /dev/ttyACM0, a 4 KiB --read at 0x40000 came back byte-identical to the saved image, every --write of the application at 0x40000 was verified by the device's own SHA-256 (f8cb3455 for the restored 32299f4-dirty.17f81b2 image), and after a power cycle platform reported the written identity; chip UID e8ca50f49d69, flash c86016, 4 MiB. The full command lines those entries ran were not recorded, so the README's form is the SDK flash rule's arguments plus --write --start --file, not a line copied from a run; the record now also names this as the first-install path. Revised 2026-11-16 (core-log entry 36): that unrun form was wrong. Run against the ROM bootloader, `--write --start=0x40000 --file=<image>` handshakes, reads chip ID e8ca50f49d69 and then reports `No input file is found to write to flash` and `All programming failed` with nothing written; adding `--flash` and `--len=0xacaf0` (hex is required -- a decimal length is rejected by the argument parser) wrote 707,312 bytes, the device's XIP SHA-256 matched the host's at `c64c7193...`, and after a power cycle `platform` reported the written identity. The README and the hint printed by tools/tinytang_flash.py now give the form that was run."

- record_id: BRD-010
  kind: BOARD
  topic_id: BRD
  title: "J5 combines the 1S battery and differential speaker connections"
  status: VERIFIED
  verified_date: 2026-10-20
  statement: "On Tang Console PCB 32001C, J5 is a right-angle 2x2 2.00 mm socket shared by the battery and speaker. Looking directly into the socket with its two contacts per row, the face is GND at top left, +BATT at top right, AUDIO_OUTP/AUDIO_OUTN across the bottom row; the speaker pair is differential and neither bottom contact is a battery connection. The schematic assigns J5 pin 1 GND, pin 2 AUDIO_OUTP, pin 3 +BATT and pin 4 AUDIO_OUTN, calls for a 3.7 V one-series Li-ion battery and marks +BATT 4.2 V maximum. Its TP4057 charger has a 1.8 kOhm PROG resistor and receives either 5V_USB or 5V_USB_S through separate Schottky diodes and the LP5300 protection stage. Sipeed's errata says the bottom-side GND and BAT silkscreen markings are swapped on PCB revisions 32001, 32001B and 32001C; the top-side markings are correct."
  consequence: "A single 3.6/3.7 V nominal, 4.2 V maximum Li-ion cell connects negative to J5 face top-left and positive to face top-right; a 2S pack must never be used. With the cell fitted, applying ordinary 5 V USB power to either board USB power rail automatically powers the board and charges the cell. Use the connector-face map rather than transferring the PCB pad layout or the erroneous bottom silkscreen to the socket, and verify a harness at the socket contacts before attaching a cell."
  sources:
    - "Sipeed Tang Console schematic Tang_Mega_138K_Console_32001C__Schematics.pdf, Rev 1.3, sheets PWR_MAIN and AUDIO, https://dl.sipeed.com/fileList/TANG/Console/02_Schematic/Tang_Mega_138K_Console_32001C__Schematics.pdf"
    - "Sipeed Tang Console 32001C interactive BOM, J5 value Conn_02x02_Odd_Even and footprint PinSocket_2x02_P2.00mm_Horizontal, https://dl.sipeed.com/fileList/TANG/Console/03_Designator_drawing/Tang_Console_32001C_ibom.html"
    - "Sipeed Tang Console errata, all three listed PCB revisions: bottom-side BAT and GND labels must be swapped, https://en.wiki.sipeed.com/hardware/en/tang/tang-console/errata-console.html"
    - "User bench measurements on this Tang Console 138K, 2026-10-20"
  verification: "With all four socket contacts mapped individually, USB power placed charger voltage on the top-right contact relative to top-left ground and the known speaker contacts occupied the bottom row. A current-limited bench supply applied correctly at 4.00 V booted the board immediately into two-wire mode and measured 0.343 A at idle; the earlier wrong-contact test drew only 0.037 A and left the PMOD power contacts at 1.28 V. The board then booted and ran from a 3.6 V 18650, and with that cell still connected the user applied USB power and confirmed that the onboard charger charged it. With no cell fitted, a handheld meter read 4.37 V on the internal BAT pad; that open-terminal reading is an observation, not the cell charge limit, for which the schematic's 4.2 V maximum remains authoritative."

- record_id: BRD-011
  kind: BOARD
  topic_id: BRD
  title: "The desktop core's I2C bus is the populated USB-A port's data pair, shared with the Wii controller"
  status: VERIFIED
  verified_date: 2026-10-25
  statement: "On the populated USB-A port (BRD-003) Adafruit's Wii Nunchuck Breakout Adapter carries a 10 kOhm pull-up on each line from the port's 5 V VBUS, level-shifted for 3 to 5 V, and its STEMMA QT connector chains further I2C devices; TinyNES measures about 3.0 V at the FPGA pin with the adapter alone (TinyNES WII-002). Adafruit's DS3231 breakout carries its own pull-ups and uses the STEMMA QT colours red 3.3 V, black GND, blue SDA, yellow SCL. The DS3231 answers at 7-bit address 0x68; its registers 0x00 to 0x06 are BCD seconds, minutes, hours, day, date, month and year, and bit 7 of 0x0F is OSF, set from power-up until software clears it. A Wii extension controller answers at 0x52 (TinyNES WII-001): its wake-up is 0x55 to 0xF0 and 0x00 to 0xFB, six bytes at 0xFA identify it, and six at 0x00 are format-1 data, with a pause after setting the pointer before the read. On this board the Classic Controller on the adapter NACKed its wake-up from an engine that drove SCL without reading it back and ACKed it from one that waits for SCL to rise, which is consistent with it stretching the clock, though no scope trace was taken; after a repeated START it ACKed the read address but sent 0xff."
  consequence: "From desktop ABI 1.5, fpga/desktop/desktop_pmod.sv runs fpga/desktop/i2c_master.sv always on, with SDA on D+ (H13) and SCL on D- (G13) as open-drain lines with PULL_MODE=UP (fpga/desktop/desktop.cst), and no /tinytang.ini declaration; the registers are 0x140 to 0x164 (fpga/desktop/README.md). The engine runs on sys_clk at 50 MHz at about 100 kHz and reads SCL back: after releasing SCL it waits until the line reads high before timing the high half, and SCL held low for 1 ms ends the transfer, or the whole scan, as a NACK with both lines released, so an empty port, which the pull-downs hold low, cannot hang it. A read writes the register, sends STOP, waits 200 us and reads in a separate transaction, which the DS3231 also accepts since it keeps its pointer across a STOP. A scan probes 0x08 to 0x77 with a one-byte NACKed read, so it never writes to a device; it finds the DS3231 but not the Wii controller, for a reason not established, so tangi2c read and write, not scan, are how the controller is reached. ports/bl616/phosphor/pmod_sockets.cpp sets tang_core_i2c_bus() after a tangload of core 0x54 at ABI 1.5 or later; ports/bl616/tang_i2c.cpp's tangi2c (scan, read, write, rtc, auto) refuses with any other core, and ports/bl616/tang_clock.c keeps UTC in the DS3231, 24-hour mode with ISO weekdays, treats OSF as no valid time and takes the zone from /tinydesk_tz. A game core loaded in its place drives the same pair as its own controller bus, and the RTC keeps counting unread meanwhile. The 200 us pause, the 1 ms timeout and the 100 kHz rate are implementation choices, not protocol limits. Since core-log entry 41 the devices hang off a PCA9548A at 0x70 (BRD-012): the DS3231 is on channel 6 and the Wii adapter on channel 0, ports/bl616/tang_i2c_mux.c routes those two addresses to their channels, and everything below still holds within a channel. A crossed SDA/SCL pair anywhere upstream of the devices silences the whole chain: on 2026-10-25 a replacement cable whose two centre conductors were swapped returned a NACK to 0x70, 0x68 and 0x52 and to every address of a scan, and the firmware cannot tell that from an absent chain, since both lines idle high through the FPGA's pull-ups and the engine's registers 0x140 to 0x164 expose no line levels; re-terminating the pair with SCL on D- brought 0x70, 0x52 and 0x68 back with no firmware change."
  sources:
    - "TinyNES, .ai/core-reference.md records WII-001 and WII-002 at b5e1899, and fpga/ae350_soc/wii_pads.sv (SCL read-back, 1 ms timeout, CONVERT_US 200)"
    - "Adafruit DS3231 Precision RTC Breakout and Wii Nunchuck Breakout Adapter (4836) product pages, as carried in this file's earlier PMOD-007 and TinyNES WII-002"
    - "This project's fpga/desktop/i2c_master.sv, fpga/desktop/desktop_pmod.sv, fpga/desktop/desktop.cst, tools/tests/sim/tb_i2c_master.sv, tools/tests/sim/tb_desktop_pmod.sv, ports/bl616/tang_i2c.cpp, ports/bl616/tang_clock.c and ports/bl616/phosphor/pmod_sockets.cpp"
  verification: "On this board on 2026-10-23 (core-log entry 23), with the adapter and the DS3231 on one STEMMA QT chain: the first ABI 1.5 core, whose engine did not read SCL, reached the DS3231 but NACKed the controller's wake-up; with SCL read-back the wake-up writes ACKed and every read gave 0xff; with STOP, 200 us and a separate read, desktop.bff603129045.bin read the identity 00 00 A4 20 01 01 and data a0 20 10 62 ff ff, byte 5 going to bf while the user held B, while scans found only 0x68. The DS3231 had lost its time (OSF set, 2000-01-01), was set with tangi2c rtc set, then held UTC across reboots and a TinyNES session, and the user set the zone in Date & time and accepted the desktop clock across a reboot. tb_i2c_master and tb_desktop_pmod failed on each of six planted engine faults. The pin voltage with both boards' pull-ups was not measured. Revised 2026-10-24 (core-log entry 41): a PCA9548A switch was placed between the port and the devices, so both are now reached through a channel; BRD-012 records the switch. Revised 2026-10-25 (core-log entry 44): a crossed replacement cable produced a NACK at every address with the chain fitted and working before and after, which establishes that the crossing and not a fault behind it silences the bus, and that the engine cannot report the difference. Revised 2026-10-28 (core-log entry 63): a genuine nunchuck on the adapter answered ff ff ff ff ff ff for its data until it was woken with 0x55 to 0xF0 and 0x00 to 0xFB, then reported normally; that is a sleeping part (WII-001), and it is distinct from the Classic Controller result above, which came after its wake-up ACKed on an engine that read with a repeated START. The nunchuck is now read as the desktop pointer (WII-002)."

- record_id: BRD-012
  kind: BOARD
  topic_id: BRD
  title: "The PCA9548A switch in front of the USB-A I2C devices"
  status: VERIFIED
  verified_date: 2026-10-26
  statement: "TI's PCA9548A (SCPS143G) is an eight-channel bidirectional translating switch, not a master: one upstream SCL/SDA pair fans out to SC0-7/SD0-7, and every transaction still comes from whoever drives the upstream pair. Its 7-bit address is 1110 A2 A1 A0, 0x70 to 0x77, and Adafruit's breakout leaves A0-A2 low, so 0x70. The control register is one byte, one bit per channel, sent as the byte after the address; more than one channel may be enabled, and a channel becomes active only after the STOP. A power-up reset, and a low on RESET, deselect every channel. If more than one byte is received the part keeps the last. The bus runs to 400 kHz, VCC is 2.3 to 5.5 V, the I/O is 5 V tolerant, and the pass gates clamp the passed high level to VCC."
  consequence: "The card's devices sit on channels of one switch at 0x70 (BRD-011 has the bus itself): channel 0 the Adafruit Wii adapter at 0x52, channel 6 the DS3231 at 0x68, channel 7 Adafruit's MCP23017 8xMOSFET solenoid board at 0x20 (BRD-013), and 1 to 5 unassigned: a LIS3MDL magnetometer answered 0x3d at 0x1c/0x0f on channel 1 until the user took it off the bench on 2026-10-25, and no constant or name for that channel remains. ports/bl616/tang_i2c_mux.c holds that map and the routing rule: 0x52 and 0x68 always select their own channel, the switch's own address never does, and any other address stays on whichever channel `tangi2c mux` selected, so a read of an unmapped device after an RTC access goes to the RTC's channel and NACKs. The switch cannot be read without being written: the engine sends a register byte ahead of a read and the part takes that byte as its control value, so the firmware probes by writing back the value it believes is selected and never trusts a read of 0x70. Because the FPGA engine's once-a-second read (0x158) cannot select a channel, `tangi2c auto on` is refused while the switch is fitted and the clock's software read carries the RTC. `tangi2c scan` walks all eight channels, and since the switch answers 0x70 on every one, its own reply is taken out of each count. A core that drives H13/G13 itself cannot select a channel, so tang_core_load() points the switch at channel 0 before programming, which keeps a game core's controller reachable. With no switch fitted the same firmware probes at 0x70, sees no answer and talks on the direct bus as before. ports/bl616/tang_i2c_mux_name() names channel 0 wii, 6 rtc and 7 ir, and every other channel unassigned; channel 7's name is stale, since the MLX90614 it was given for has been removed for good, and the firmware does not yet route 0x20 to channel 7, so each access to the solenoid board needs `tangi2c mux 7` first. The MLX90614 answered its address but returned 00 to every register read (0x03, 0x06, 0x07 and 0x0e tried) while the DS3231 read correctly through the same engine; it was removed before the cause was found, so that question is closed unanswered. Channel 7 now carries a device that answers every read and write, with its own pull-ups (BRD-013)."
  sources:
    - "TI PCA9548A datasheet SCPS143G (Rev. G, March 2021), sections 1, 3, 8.4 to 8.6 and 9.2.1"
    - "This project's ports/bl616/tang_i2c_mux.c, ports/bl616/tang_i2c_mux.h, ports/bl616/tang_i2c.cpp and ports/bl616/tdsh_tang_flash.c"
    - "The Adafruit PCA9548A breakout in use, unmodified, its address pins left low"
  verification: "On this board on 2026-10-24 (core-log entry 41) with the switch in place: the firmware before this cycle found 0x70 and no RTC, and the new one reports the switch, scans channel 0 with 0x52, channel 1 with 0x1c, channel 6 with 0x68 and the others with only the switch, reads 0x3d at 0x1c/0x0f after `tangi2c mux 1`, and set and read back the DS3231 through channel 6 with OSF clear and the clock showing the correct local time. The first build's `tangi2c mux` status deselected the bus it was reporting; it was corrected before the deployed build. The pull-up rail and the pin voltage with the switch fitted were not measured. Revised 2026-10-25 (core-log entry 44): the magnetometer is off the bench, channel 1 is unassigned, and channel 7 holds an MLX90614 at 0x5a that ACKs its address and returns 00 for registers 0x03, 0x06, 0x07 and 0x0e while the DS3231 read 35 28 21 07 25 10 26 through the same engine; the firmware now names the channels wii, rtc and ir only. Revised 2026-10-26 (core-log entry 45): the user removed the MLX90614 permanently and fitted the MCP23017 solenoid board on channel 7, where `tangi2c scan` found 0x20 alone; the firmware's map is unchanged. Revised 2026-10-28 (core-log entry 63): channel 0's adapter now carries a Wii nunchuck, which ports/bl616/tang_wiipad.c reads at 0x52 on every desk poll while the desktop core is loaded; 0x52 still routes to channel 0 by address, so the nunchuck and the RTC on channel 6 leave each other alone. Revised 2026-10-30 (core-log entry 83): the solenoid board was removed and channel 7 now carries Adafruit's MPR121 cap-touch breakout at 0x5a (BRD-015); the earlier identification of product 1982 as an MLX90614 was wrong, and the device that answered 0x5a and returned 00 to every register read in October was this cap-touch part, read the same way."

- record_id: BRD-013
  kind: BOARD
  topic_id: BRD
  title: "Adafruit's MCP23017 8xMOSFET board on channel 7: an I/O expander at 0x20 with no reset from the Tang"
  status: VERIFIED
  verified_date: 2026-10-26
  statement: "Adafruit's schematic 'MCP23017 8xMOSFET rev B' (dated 2025-04-14) puts a Microchip MCP23017 on two STEMMA QT I2C connectors with its own SCL and SDA pull-ups to VCC, A0 to A2 pulled low behind the ADDR0 to ADDR2 jumpers, and RESET pulled up with no connector pin; GPA0 to GPA7 drive the eight output stages (BRD-014), GPB0 to GPB7 come out on JP6 beside ground on JP7, and INTB and A2 to A0 come out on JP4. The 7-bit address is 0100 A2 A1 A0, so 0x20 with the jumpers open. Microchip's DS20001952D (Rev D, June 2022) gives, with IOCON.BANK = 0, IODIRA and IODIRB at 0x00 and 0x01 (1 = input, power-on 0xff), IOCON at 0x0a and 0x0b, GPPUA and GPPUB at 0x0c and 0x0d (weak pull-ups, 40 to 115 uA at VDD = 5 V), GPIOA and GPIOB at 0x12 and 0x13 (pin levels), and OLATA and OLATB at 0x14 and 0x15 (output latches), with every register other than IODIR 0x00 at power-on, the address pointer incrementing after each byte by default (SEQOP = 0), and every I/O pin limited to -0.6 V to VDD + 0.6 V. Rev D makes GPA7 and GPB7 output only on the MCP23017 and states that IO7 must be set to 0 (output) over I2C; the 2007 DS21952B still lists both as bidirectional."
  consequence: "The board is reached through channel 7 of the switch (BRD-012) with the desktop core's engine unchanged (BRD-011): register writes, multi-byte reads through the engine's STOP-then-read and the pointer's auto-increment all work, so driving it needs no gateware change. Channel B gives seven inputs, GPB0 to GPB6, read from GPIOB with GPPUB set and wired as switches to ground, never taken above the board's VCC; GPB7 has to be made an output, so JP6 pin 8 is driven and must not be wired to a source, while GPA7 is unaffected in its use as an output. Because nothing on the Tang can reset the chip, its directions and latches survive a BL616 reset, a firmware update and a game core taking the bus, and only loss of the board's own power returns it to all inputs with the gates held off; under the user's decision of 2026-10-26 the outputs keep their state across all of those, so firmware has to adopt the latches of a chip it finds configured rather than reinitialise it. No firmware drives the board yet. The board's VCC rail, the value of its I2C pull-ups and the use of INTB are not established."
  sources:
    - "Adafruit, 'MCP23017 8xMOSFET rev B' schematic, sheet 1/1, dated 4/14/2025, as held by the user at /home/vash/Desktop/manual/adafruit_products_schem.png"
    - "Microchip MCP23017/MCP23S17 datasheet DS20001952D (Rev D, June 2022), Features, Table 2-1, Tables 3-1 and 3-5, section 3.5.1 and electrical characteristics D070; https://ww1.microchip.com/downloads/aemDocuments/documents/APID/ProductDocuments/DataSheets/MCP23017-Data-Sheet-DS20001952.pdf, SHA-256 63cb5f2bec44434cdeeada1790d0316c9dc06b33febb489ad87bb0e2d540496a"
    - "Microchip DS21952B (Rev B, 2007), the older revision held by the user at /home/vash/Desktop/manual/mcp23017.pdf, superseded by Rev D on GPA7 and GPB7"
  verification: "On this board on 2026-10-26 (core-log entry 45), firmware 462f6e2-dirty.ec043f4 with the desktop core loaded and `tangi2c mux 7` before each access: `tangi2c scan` found 0x20 alone on channel 7; 0x00 to 0x07 read ff ff 00 00 00 00 00 00, IOCON read 00 00, 0x0c to 0x13 read 00, and 0x12 to 0x15 read 00 00 00 00, the datasheet's power-on values; GPPUB written 7f read back 7f and GPIOB then read 7f with nothing wired; with IODIRA 00, OLATA 55 and aa read back on GPIOA as 55 and aa; IODIRA ff, GPPUB 00 and OLATA 00 were restored and read back, after which OLATA 01 and IODIRA 00 were set at the user's request and left so. Grounding an input, the board's VCC rail and the GPB7 restriction were not exercised."

- record_id: BRD-014
  kind: BOARD
  topic_id: BRD
  title: "The solenoid board's output stages: AO3406 low-side switches, with LEDs and flyback diodes on V+"
  status: SOURCED
  verified_date: 2026-10-26
  statement: "On the schematic of BRD-013 each GPAn drives the gate of an Alpha and Omega AO3406 N-channel MOSFET with a 10 kOhm gate pull-down to ground; the drain is OUTn on the 2.54 mm terminals JP2 and JP3, which alternate OUT pins with V+ pins, a 1N4148 runs from OUTn to V+, and a red LED in series with 10 kOhm runs from V+ to OUTn. V+ and ground come in on the 2-pin 3.5 mm terminal X1, decoupled by 22 uF 35 V, and nothing on the sheet joins V+ to VCC. AOS's AO3406 datasheet (Rev 8.1, December 2023) gives VDS 30 V, VGS +-20 V, ID 3.6 A at 25 C and 2.9 A at 70 C, VGS(th) 1.5 V minimum, 2 V typical and 2.5 V maximum at 250 uA, RDS(on) under 50 mOhm at VGS = 10 V and under 70 mOhm at VGS = 4.5 V and nothing specified below 4.5 V, 1.4 W at 25 C, and 100 C/W typical, 125 C/W maximum junction to ambient steady-state."
  consequence: "A channel's LED lights only when V+ is powered, so an unpowered board shows nothing when an output is on, and continuity from OUTn to ground is the check without V+. The gate swings to the MCP23017's VDD, the board's VCC, which is not established; at 3.3 V the gate is above the maximum threshold but the on-resistance is not specified, so each solenoid's current has to be checked against the stage, and the 1N4148 is its only flyback path. V+ is bounded by the AO3406's 30 V and the 35 V capacitor. No supply or solenoid was fitted on 2026-10-26."
  sources:
    - "Adafruit, 'MCP23017 8xMOSFET rev B' schematic, sheet 1/1, dated 4/14/2025, as held by the user at /home/vash/Desktop/manual/adafruit_products_schem.png"
    - "Alpha and Omega Semiconductor AO3406 datasheet, Rev 8.1, December 2023, as held by the user at /home/vash/Desktop/manual/AO3406.pdf"
  verification: "Not confirmed on this board. On 2026-10-26 (core-log entry 45) GPIOA followed OLATA at 55 and aa, which shows the gates are driven, but V+ was not powered, so no stage, LED or flyback path has conducted; the user will test with a supply later."

- record_id: BRD-015
  kind: BOARD
  topic_id: BRD
  title: "The cap-touch breakout on channel 7 is read through register 0 only"
  status: VERIFIED
  verified_date: 2026-10-30
  statement: "The device on the switch's channel 7 is Adafruit's 12-Key Capacitive Touch Sensor Breakout (MPR121, product 1982) at its factory address 0x5a, ADDR pulled to ground. It accepts register writes with auto-increment, including Adafruit's whole init sequence, but a register read returns the same byte whichever register is asked for: the part clears its register pointer on a STOP, and this core's I2C engine never issues a repeated START (it sends STOP, waits 200 us, then reads, which the DS3231 tolerates and the Wii controller requires). Only the register a pointer-less read lands on is therefore readable, which is the touch status at 0x00, two bytes, one bit per electrode."
  consequence: "The sensor is configured by writing and used by polling 0x00: `tangtouch` runs Adafruit's sequence (0x80=63 soft reset, 0x5e=00, filters at 0x2b-0x35, 0x5b=00, 0x5c=10, 0x5d=20, thresholds 0x41-0x5a at 12/6 counts, then 0x5e=8c to enable twelve electrodes) and then reads touch status. Because only 0x52 and 0x68 are routed by address, every access re-selects channel 7 and is retried; the desk clock's RTC read moves the switch to channel 6 once a second and a single unretried read fails when it does. A combined-format read mode was built into i2c_master.sv on 2026-10-30 and passes its testbench, but on the board it fails against both this part and the DS3231 at every speed and sequence tried, so it is not in the design and must not be assumed available."
  sources:
    - "Adafruit product 1982 page and learn guide, 'Pinouts': MPR121, I2C address 0x5a with ADDR low, 0x5b/0x5c/0x5d by strapping, 3-5 V VIN with on-board regulator and level shifting, calibrates at start-up with nothing touching"
    - "adafruit/Adafruit_MPR121, Adafruit_MPR121.cpp begin(): the init sequence, and the CONFIG2 read of 0x24 as its identity check"
    - "TinyTang's fpga/desktop/i2c_master.sv header: the STOP-then-read design and why a repeated START was never used"
    - "ports/bl616/tang_i2c.cpp: command_touch(), touch_begin() and the per-access mux select"
  verification: "On this board on 2026-10-30 through the deployed firmware: after the init sequence the touch status read 00 00 with nothing touching, 01 00 while a finger was held on a pad across sixteen polls, and back to 00 00 across ten polls after it was lifted; `tangtouch watch 45` then logged none, 0x0001 E0, none, 0x0001 E0, none as the finger landed and lifted twice. Register reads of 0x00, 0x01, 0x02, 0x1e, 0x2b, 0x5b, 0x5d and 0x5e all returned the same byte before the init, which is the pointer-clearing behaviour the consequence describes. Revised 2026-10-30 (core-log entry 83): channel 7's contents changed from the MCP23017 solenoid board to this part, and the STOP-read constraint was established here."

- record_id: BRD-016
  kind: BOARD
  topic_id: BRD
  title: "The MCU USB-C socket carries the FT2232's JTAG and UART; the FPGA socket is bare pins"
  status: SOURCED
  verified_date: 2026-12-02
  statement: "The Tang Console 138K exposes two USB-C sockets and they are not interchangeable. The one labelled MCU is the FT2232 bridge: JTAG plus a USB-UART that appears on Linux as /dev/ttyUSB1. The one labelled FPGA is raw pins, and nothing enumerates on it unless the loaded design itself implements a USB core."
  consequence: "The socket is a precondition for every host-side tool this project relies on, not a troubleshooting step: on the MCU socket the host sees the 0403:6010 debug bridge (BRD-004) and the one-wire core UART; on the FPGA socket a host that sees no device is measuring the socket and not the board or the firmware. This path is also distinct from the BL616's CDC console at ffff:5454, which belongs to the OTG connector, so a missing console and a missing debug bridge have different causes and different sockets."
  sources:
    - "philtomson/tang-console-138k-notes, README.md 'Quick facts' (MIT, 6 commits, dated 2026-09-29), fetched 2026-12-02: 'Plug the USB-C cable into the port labelled MCU, not FPGA. MCU is the FT2232 bridge: JTAG + a USB-UART (/dev/ttyUSB1 on Linux). FPGA is raw pins with nothing enumerating unless your design has a USB core.'"
  verification: "Not confirmed on this project's board. Read from a third-party field-notes repository whose board is a Tang Console, PCB revision 32001C, GW5AST-LV138PG484AC1/I0 revision C, and which records the same two DDR3 devices as BRD-001. The socket labelling agrees with this file's BRD-004 and TCTL-005, which describe the same FT2232 path without naming the sockets."

- record_id: BRD-017
  kind: BOARD
  topic_id: BRD
  title: "The second Tang Console 138K, and how it compares with the first"
  status: VERIFIED
  verified_date: 2026-12-23
  statement: "This project has two Tang Console 138K boards. The first has BL616 chip ID e8ca50f49d69 (BRD-009); the second, new on 2026-12-23, has 7488a8691d89, the same 4 MiB flash part (JEDEC c86016) and an FPGA the user read as revision C. The second board's whole BL616 flash as delivered is byte-identical to the first board's backup of 2026-09-26 (FLS-004), SHA-256 d0bce6135adf15cf9493a7c3f5d4b2310b33746f08151da2876019730d85e217: the same Sipeed loader, stock application and vendor data record, with everything else erased. The TinyVCMI image tinyvcmi-pal8-s8.bin trained its DDR3 with error 0, lanes 1111 and 422 trials, passing taps 51, 55, 48 and 51 on lanes 0 to 3, against 51, 53 to 54, 44 to 45 and 48 to 49 in the first board's last four logged runs."
  consequence: "The records about the first board's loader, flash layout, pins and DDR3 image applied unchanged to the second in everything exercised so far. The vendor data record carries nothing unique to a board, so boards are told apart by the chip ID, which BLFlashCommand prints. Bluetooth pairings on a card were made with one board's radio address and are expected to need making again on the other."
  sources:
    - "BLFlashCommand's log of the read and the write, 2026-12-23; the backup tang-console138k-board2-bl616-backup-20261223.bin in Tang-Console-138K-backups"
    - "TinyVCMI build/runs/up-20261223T172424/ctrl.log and the four up-20261216 and up-20261217 runs before it"
  verification: "Read, compared and run on 2026-12-23 (core-log entry 92). The DDR3 result is one start; repeated cold starts were not run. The PCB revision text and the second board's FPGA flash were not read, and the Bluetooth expectation was not tested."

- record_id: PMOD-001
  kind: BOARD
  topic_id: PMOD
  title: "The dock's two PMOD sockets, and Sipeed's interleaved pin numbering"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "The dock carries two PMOD sockets. PMOD1, beside the HDMI port, exposes PMOD1_IO0-IO7 on FPGA balls W19 W20 F19 F20 E22 D22 E21 D21, and PMOD0 exposes PMOD0_IO0-IO7 on V18 V19 G21 G22 F18 E18 C22 B22, all LVCMOS33. Sipeed's IO numbering interleaves the socket rows: IO0, IO2, IO4 and IO6 are Digilent module pins 1-4 and IO1, IO3, IO5 and IO7 are pins 7-10, so a connector index is Sipeed's IO number and not the linear pin order. Turning a module over swaps pins 1-4 with pins 7-10 while GND stays on pins 5/11 and VCC on 6/12."
  consequence: "This is the board half of the PMOD story, and it is kept in Tang-Phosphor's own reference, where the constraint file (src/boards/console138k_pmod.cst) and the personalities (src/pmod/) live; this project cites it rather than copying it, so the dock does not acquire a second, driftable source. It matters here only because the firmware chooses which core image to load, and a personality built into that image has to match what the user has seated."
  sources:
    - "Tang-Phosphor, .ai/core-reference.md, the 'Dock PMOD Sockets' record"
    - "Tang-Phosphor, src/pmod/pmod_slot.sv: the socket and orientation comment"
  verification: "Read from Tang-Phosphor's reference and pmod_slot.sv. Not measured on this bench; the underlying dock facts were confirmed during Tang-Phosphor's own OLED bring-up, which this project has not repeated."

- record_id: PMOD-002
  kind: EXTERNAL
  topic_id: PMOD
  title: "The tinytang.ini socket contract, and which project owns its parser"
  status: SOURCED
  verified_date: 2026-10-23
  statement: "PMOD modules carry no identification pins, so physical seating cannot be detected and the gateware can only be told what is attached. Tang-Phosphor therefore makes /tang.ini at the SD-card root the contract between what is seated and what the core drives: flat keys under one [tang] section, pmod0 = <module> and pmod0_flip = yes or no, and the same for pmod1. A missing file, or a socket with no entry, leaves that socket released, so the absent file is the safe state. Unknown module names, a vga_j1 without its vga_j2 partner, and flip for a module that is not flip-safe are refused rather than guessed. Tang-Phosphor's reference assigns the parser to the firmware that owns the SD card and the transport, naming Tang-Control there, while the registry of supported personalities lives beside the RTL that implements it. TinyTang keeps the same contract under /tinytang.ini (core-log entry 27)."
  consequence: "That assignment lands here: Tang-Control was retired into TinyTang, and the parser is ports/bl616/tang_ini.c, applied after every tangload by ports/bl616/phosphor/pmod_sockets.cpp (PMOD-006 has its behaviour and the qualified layouts). TinyTang keeps the file, the [tang] section and the safe missing-file state but no longer follows the per-socket keys: by the user's direction on 2026-10-23 it supports exactly two layouts, each module in a fixed socket and right side up with no flip or swap, named by one key, layout = i2s2_oled (I2S2 in PMOD1 beside HDMI, OLEDrgb in PMOD0) or layout = vga (PmodVGA J1 in PMOD1, J2 in PMOD0), and it refuses pmod0, pmod1, pmod0_flip and pmod1_flip by name, releasing both sockets. A file written for Tang-Phosphor's contract therefore declares nothing here."
  sources:
    - "Tang-Phosphor, .ai/core-reference.md, the 'PMOD configuration file (tang.ini)' record"
    - "This project's ports/bl616/tang_ini.c and ports/bl616/phosphor/pmod_sockets.cpp"
  verification: "The contract was read from Tang-Phosphor's reference; this firmware's implementation of it is hardware-qualified in PMOD-006. Revised 2026-10-11 (core-log entry 10): the consequence said nothing here reads /tang.ini, which stopped being true on 2026-10-07. Revised 2026-10-23 (core-log entry 22): TinyTang replaced the per-socket keys with the two-layout key, and the flip exception it had kept no longer arises. Revised 2026-10-23 (core-log entry 27): the file is now /tinytang.ini; the contract itself is unchanged."

- record_id: PMOD-004
  kind: EXTERNAL
  topic_id: PMOD
  title: "On the merged Phosphor core the socket control register is 0xc0, and both sockets power up released"
  status: VERIFIED
  verified_date: 2026-10-06
  statement: "In Tang-Phosphor's merged player core, the one TinyTang loads as phosphortang.bin, the socket control word is 0xc0: bit 0 holds the renderer, bits 4-7 are the PMOD0 personality, bits 8-11 the PMOD1 personality, bit 12 marks PMOD0 seated upside down and bit 13 PMOD1, and a read adds the renderer's frame selector at 18:16. Personalities are 0 none, 1 oledrgb, 2 vga J1, 3 vga J2 and 4 rotary encoder (PMOD-006 adds 5, I2S2). Both sockets power up released, which is that project's safe state, so nothing is driven until a host declares it, and the host is the only party that validates a declaration, because it is the only party that knows what the user wrote. Tang-Phosphor's bring-up core uses the same layout at register 0x10, with 0x14 as scratch and a power-on default of the panel on PMOD0."
  consequence: "TinyTang declares the sockets from /tinytang.ini after every tangload of core 0x50 (PMOD-006); scripts/tinyphosphor.tdsh no longer declares them. Bit 0 must not be used for stream routing, which moved to 0xa8 (PHOS-011). The bring-up core's register 0x10 is not extended-protocol frame type 0x10 (EXTCTL-001), which is a transport opcode; the two must not be conflated."
  sources:
    - "Tang-Phosphor b7ec367: src/debug/debug_regs.sv, docs/debug-registers.md, and its .ai/core-reference.md records on the 0x10 socket control register and on socket control and stream routing in the merged player map"
    - "Tang-Phosphor src/pmod_mirror_core.sv: PERS_NONE through PERS_ENC"
  verification: "On this board on 2026-10-06 phosphor.tdsh declared 0x2410, 0xc0 read 0x2410 before, during and after two tracks, the panel frame counter at 0xd8 advanced throughout and the panel signature matched the source at 0x76491800; the user confirmed the OLED lit (core-log entry 45). Revised 2026-10-11 (core-log entry 10): folded in the bring-up core's 0x10 map from the retired PMOD-003, and replaced the consequence's 'until the parser exists' with the parser that now exists."

- record_id: PMOD-006
  kind: EXTERNAL
  topic_id: PMOD
  title: "How TinyTang applies /tinytang.ini, and the hardware-qualified PMOD declarations"
  status: VERIFIED
  verified_date: 2026-10-23
  statement: "Tang-Phosphor's socket word at 0xc0 selects personalities 0 none, 1 OLEDrgb, 2 PmodVGA J1, 3 PmodVGA J2, 4 encoder and, when compiled in, 5 I2S2 stereo PCM playback, which the merged core enables from register ABI 1.10 (0x04 reads 0x0001000a). The socket flip bit swaps the two signal rows; for a single-row Pmod ENC it also selects row 7-12 instead of row 1-6 without requiring the component side to face down. PmodVGA J1 carries red and blue, and J2 carries green and sync; the component-side-up seating exercised on this dock puts J1 on PMOD1 and J2 on PMOD0. Both sockets reset released, and the firmware must declare the fitted modules."
  consequence: "ports/bl616/tang_ini.c parses /tinytang.ini with no card or core access, so tools/tests/test_ini.sh checks it on the host, including that docs/tinytang.ini declares i2s2_oled with nothing to say. The file names one of two layouts under [tang], layout = i2s2_oled or layout = vga (PMOD-002), and tang_ini_word() turns it into each core's word in TinyTang's copy of Tang-Phosphor's personality numbering: vga is PMOD0 vga_j2 and PMOD1 vga_j1, 0x0230, on both cores; i2s2_oled is PMOD0 oledrgb and PMOD1 i2s2, 0x0510, on Phosphor, and PMOD0 oledrgb with PMOD1 released, 0x0010, on the desktop core, which would refuse the I2S2 and release the OLED with it; no word sets a flip bit. After every successful tangload, ports/bl616/phosphor/pmod_sockets.cpp asks the core for its ID and, for ID 0x50 at ABI 1.8 or later or ID 0x54 (TinyTang's desktop core) at ABI 1.0 or later, writes that core's word to 0xc0 and reads it back, masking the frame selector at 18:16; other cores, including the bring-up core whose 0x04 is not an ABI, get nothing. Since desktop ABI 1.5 the desktop core accepts a word only when each socket is 0 or 1 (none or OLEDrgb) or the pair is VGA J1 and J2 in either order (fpga/desktop/desktop_regs.sv supported_word, personality bitmap 0x0000000f at 0x08); its I2C (6) and i2c_uart (7) personalities, from desktop ABI 1.3 and 1.4, were removed when its I2C bus moved to the USB-A port (BRD-011), so 0x0160, 0x0610 and 0x0710 are now refused; any other word, one naming encoder or i2s2 included, is refused whole with status 6 and the sockets keep their previous state, released after a load, and the console prints 'tinytang.ini: the core did not take the socket declaration'. A missing file or a file with no layout line releases both sockets; an unknown layout, and any pmod0, pmod1, pmod0_flip or pmod1_flip line, release both with a line-numbered console note naming the two layouts; unknown keys, other sections and keys outside [tang] are warned about and ignored. tangini shows the layout, the loaded core's word and whether it holds it, and tangini apply resends it. The layout qualified so far is i2s2_oled on the desktop core, 0x0010, the OLED in PMOD0 drawing the OLED terminal (core-log entry 22) and, since core-log entry 24, the text of `oled print`, which is now the only thing the firmware draws on it; vga at 0x0230 rests on the per-socket qualification below, and i2s2_oled on Phosphor, 0x0510, the I2S2 in PMOD1, is untested. Layouts verified under the earlier per-socket keys are I2S2 normally seated on PMOD0 with PMOD1 released (0x0050), encoder face up on PMOD1 row 7-12 with PMOD0 released (0x2400), OLED normally seated on PMOD0 with that encoder (0x2410), and PmodVGA with PMOD0 vga_j2 and PMOD1 vga_j1, neither flipped (0x0230); on the desktop core, OLED normally seated on PMOD0 with PMOD1 none (0x0010), driving the OLED Terminal app's 24x16 display, and OLED on PMOD0 with i2c_uart on PMOD1 (0x0710), which the board accepted on 2026-10-19 (core-log entry 3). The first VGA declaration, 0x0320, did not match that physical seating; module names must follow the actual headers."
  sources:
    - "Tang-Phosphor 7cf9ede: docs/debug-registers.md (0x04 ABI 1.10, 0x00c0 personality 5), src/pmod/pmod_slot.sv (row permutation), src/pmod/pmod_enc.sv (input pins and count), src/pmod/pmod_vga.sv (J1/J2), src/pmod_mirror_core.sv (personality registry, PERS_I2S2), docs/i2s2-bringup.md (I2S2) and .ai/core-reference.md (single-row encoder flip meaning)"
    - "Tang-PSX 61974ca: .ai/core-reference.md BRD-004 and BRD-005, including the verified J1-on-PMOD1 placement"
    - "TinyTang 42e9f9b: ports/bl616/tang_ini.c, ports/bl616/tang_ini.h, ports/bl616/phosphor/pmod_sockets.cpp, docs/tinytang.ini and tools/tests/test_ini.sh; firmware 969e6ff-dirty.71fe989"
    - "TinyTang 8ce6641: ports/bl616/phosphor/pmod_sockets.cpp s_socket_cores (0x54 at ABI 1.0), fpga/desktop/desktop_regs.sv supported_word, fpga/desktop/README.md (register ABI 1.1, OLED terminal)"
  verification: "The parser passes its host test under AddressSanitizer and UBSan, which failed when the VGA pairing rule and the bad-flip refusal were each removed. On this board on 2026-10-07, entries 58-60 exercised all four listed layouts through automatic core-load declaration and read-back. Entry 58 records a full 3:19 track at 44.1 kHz with zero underruns and user acceptance of I2S2 audio and the oscilloscope. Entry 59 records encoder counts of exactly four per detent in both directions, button and switch transitions, matching OLED/source signatures with advancing panel frames and user acceptance of the image, reapplication and unknown-module rejection. Entry 60 records no VGA picture at 0x0320, mirrored HDMI and CRT images accepted by the user at 0x0230 without moving the module, then a matching /tang.ini and automatic declaration after reload. Missing-file release was verified in entry 58. No hardware test of every invalid-flip, section or VGA-pair parser case is claimed. Revised 2026-10-11 (core-log entry 10): folded in the parser's behaviour from the retired PMOD-005. On 2026-10-10 a 14-load soak of desktop.bin and phosphortang.bin declared the sockets on every load after pmod_sockets.cpp's register reads gained a retry (core-log entry 2). Revised 2026-10-14 (core-log entry 66): added the desktop core, its accepted words and its whole-word refusal, and the OLED layout the user qualified on it, the release firmware dba104c-dirty.17f81b2 with /tang.ini declaring pmod0 = oledrgb, flip no, and pmod1 = none, the OLED Terminal app drawn on the panel and accepted by the user; the panel had been dark before that declaration, which is consistent with the refusal, though the earlier file's contents were not read back. Revised 2026-10-18 (core-log entry 92): the desktop core's accepted words include the i2c personality added in core-log entry 87, and its bitmap reads 0x0000004f; the I2C layout is PMOD-007. Revised 2026-10-18 (core-log entry 96): the desktop core's I2C bus is qualified beside the OLED in both arrangements, 0x0160 and 0x0610. Revised 2026-10-19 (core-log entry 3): added desktop ABI 1.4's i2c_uart (personality 7), its 0x0710 layout and the bitmap 0xcf. Revised 2026-10-23 (core-log entry 22): the per-socket keys gave way to the two layouts and per-core words; the host test failed with the desktop core sent the I2S2 and with the old keys not releasing, and on the board the boot path declared i2s2_oled to the desktop core as 0x0010, the OLED engine counted frames, and the user accepted the OLED terminal on the panel. Revised 2026-10-23 (core-log entry 23): desktop ABI 1.5 removed personalities 6 and 7 and reports bitmap 0x0f; tb_desktop_uart checks that 0x0160 and 0x0710 are refused with status 6, and on the board the ABI 1.5 core still held 0x0010 as declared. Revised 2026-10-23 (core-log entry 24): the OLED Terminal app and its live session were removed; at 0x0010 the panel showed text printed with `oled print` from the USB console and from the desktop's Terminal. Revised 2026-10-23 (core-log entry 27): the file, the parser and every console message now name /tinytang.ini, and on the board tangini declared 0x0010 from it after the boot path loaded the desktop core."

- record_id: PMOD-008
  kind: EXTERNAL
  topic_id: PMOD
  title: "The RYLR998 LoRa module on the PMOD UART"
  status: VERIFIED
  verified_date: 2026-10-19
  statement: "Reyax's RYLR998 is an 868/915 MHz LoRa transceiver on a 5-pin 2.54 mm header: 1 VDD (2.3 to 3.6 V, 3.3 V nominal), 2 NRST (active low, 100 kOhm internal pull-up, pulled low for at least 100 ms to reset), 3 RXD, 4 TXD, 5 GND; 8N1, 300 to 115200 bps, default 115200; 17.5 mA receive and 140 mA typical transmit at +22 dBm; a built-in antenna on the RYLR998, with the RYLR998_M4 variant carrying an I-PEX MHF4 connector instead. It is controlled with ASCII AT commands: AT answers +OK, queries answer +ADDRESS=, +BAND=, +NETWORKID=, +PARAMETER=, +VER= and +CRFOP=, and an unrecognized command answers +ERR=1. This module reported +VER=RYLR998_REYAX_V1.2.4, +ADDRESS=0, +BAND=915000000, +NETWORKID=18, +PARAMETER=9,7,1,12 and +CRFOP=22."
  consequence: "TinyTang no longer supports it: core-log entry 23 removed the desktop core's i2c_uart personality (7), its UART, and the pmodlora command, at the user's direction, so nothing below is reachable from this firmware. While it was supported, i2c_uart was its transport: TXD went to pin 10 (the core's RX), RXD to pin 9 (the core's TX), NRST to pin 8, VDD to 12 and GND to 11. The header is not in PMOD order, so the five wires cross rows and must be placed by name. Its AT parser needs each command as one back-to-back line: when the firmware wrote one byte per register transaction, leaving the line idle longer than a character, the module answered +ERR=1 once per byte; the fix was the UART control register's hold bit, which let pmodlora at fill the FIFO and release it as a burst (core-log entry 3). Its default +22 dBm is legal at 915 MHz under FCC Part 15.247; the datasheet caps CE use at +14 dBm (AT+CRFOP=14)."
  sources:
    - "Reyax RYLR998 datasheet (RYLR998_EN, 9-FEB-2026 56312E30), pin description, specification and application schematic"
    - "This board: the module's AT query answers and the +ERR-per-byte behaviour before the burst fix (core-log entry 3)"
  verification: "On 2026-10-19 the module answered AT, AT+ADDRESS?, AT+BAND?, AT+NETWORKID?, AT+PARAMETER?, AT+VER? and AT+CRFOP? through pmodlora on the desktop core with no receive overrun; the per-byte +ERR=1 behaviour was reproduced three times and disappeared when the line was sent as one burst. Revised 2026-10-23 (core-log entry 23): the transport and pmodlora were removed; the module's own facts are unchanged."

- record_id: PMOD-009
  kind: PROTOCOL
  topic_id: PMOD
  title: "Personality 8 is the LoRa UART on a socket's lower row"
  status: VERIFIED
  verified_date: 2026-10-27
  statement: "Desktop ABI 1.6 gives the socket control word a further personality: 8 is an 8N1 UART on the socket's lower row, NRST on pin 8 (lane 5), TX on pin 9 (lane 6) and RX on pin 10 (lane 7), with no flip support and the pins fixed. The register window is 0x170 (write one transmit byte), 0x174 (read one received byte, and the read pops it), 0x178 (status: 0 rx available, 1 tx full, 2 rx overrun, 3 byte in flight, rx count 19:8, tx count 31:20) and 0x17c (bit 0 NRST low, bit 1 flush, bit 2 loopback, bit 3 hold). The word is accepted only as 0x0080 or 0x0800, personality 8 on one socket with the other released, and the capability word at 0x08 reads 0x0000010f. 5 is deliberately not accepted, because that is the Phosphor core's I2S2 (PMOD-004) and one word must not mean two things across cores."
  consequence: "The hold bit is a requirement rather than a convenience: a register round trip over the BL616 link is slower than one character at 115200, so a command written a byte at a time leaves the line idle between bytes and the module answers +ERR=1 once per byte (PMOD-008). ports/bl616/tang_lora.c therefore fills the FIFO with the transmitter held and then releases it, and uses the loopback bit as the test that separates an RTL fault from a wiring fault. The RYLR998 is wired VDD to pin 12, GND to 11, NRST to 8, TXD to 10 and RXD to 9; seated across pins 1-6 instead of 7-12 the module's TXD reaches no pin the core reads, the receiver picks up a floating line and the FIFO fills with noise, which the internal loopback distinguishes from a UART fault in one command."
  sources:
    - "This project's fpga/desktop/desktop_pmod.sv: personality 8 in the socket mux, the pmod_uart instance and the lane map"
    - "This project's fpga/desktop/desktop_regs.sv: the 0x170-0x17c window, supported_word's acceptance of 0x0080/0x0800, and the ABI 1.6 and capability words"
    - "This project's ports/bl616/tang_lora.c: the driver, the hold/release sequence and the diagnostics"
  verification: "Measured on the board on 2026-10-27: the core loaded and answered core 0x54 at ABI 1.6, took 0xc0 = 0x0080, and with loopback on `lora at AT` returned exactly the bytes sent; with the module seated across pins 7-12, `lora ver` answered +VER=RYLR998_REYAX_V1.2.4 and status read 0x00000000, and one AT+SEND of a framed packet moved TinyNode's counters by one frame and one packet (core-log entry 59)."

- record_id: BL6-001
  kind: SOC
  topic_id: BL6
  title: "USB register block addresses and the bits that describe the port's role"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The BL616's USB register block is at USB_BASE 0x20072000. OTG_CSR is at +0x80 and carries USB_ID_HOV_POV (bit 21), USB_CROLE_HOV_POV (bit 20), USB_SPD_TYP_HOV_POV (bits 23:22), USB_VBUS_VLD_HOV (19), USB_A_SESS_VLD (18), USB_B_SESS_VLD_POV (17), USB_A_BUS_DROP_HOV (5) and USB_A_BUS_REQ_HOV (4). The power-domain USB control register is at BFLB_PDS_BASE 0x2000E000 + 0x500, carrying PDS_REG_USB_IDDIG (bit 5) and PDS_REG_USB_DRVBUS_POL (bit 4)."
  consequence: "ports/bl616/tang_usbstat.c reads OTG_CSR and usb_ctl to report these; ports/bl616/tang_usb_role.c writes A_BUS_DROP, A_BUS_REQ, IDDIG and DRVBUS_POL. OTG_ISR is deliberately not read: its bits include pulse-or-value flags the running stack may depend on."
  sources:
    - "Bouffalo SDK, drivers/lhal/include/hardware/usb_v2_reg.h: the 0x80 : OTG_CSR block and USB_OTG_CSR_OFFSET 0x80"
    - "Bouffalo SDK, drivers/lhal/src/bflb_usb_v2.c (lines 10-31): the local defines BFLB_USB_BASE, BFLB_PDS_BASE, PDS_USB_CTL_OFFSET, PDS_REG_USB_DRVBUS_POL, PDS_REG_USB_IDDIG"
    - "Bouffalo SDK, drivers/lhal/config/bl616/bl616_memorymap.h: USB_BASE 0x20072000"
  verification: "Read on this board: usbstat prints OTG_CSR 0x00be0020 in device mode and 0x000e0010 in host mode, and usb_ctl 0x00000023 in device mode and 0x00000003 with IDDIG cleared in host mode. The bit interpretations match those values."

- record_id: BL6-002
  kind: SOC
  topic_id: BL6
  title: "320 KB of OCRAM plus 160 KB of WRAM, and this die has no PSRAM"
  status: VERIFIED
  verified_date: 2026-10-27
  statement: "The BL616's on-chip OCRAM is 320 KB at base 0x20FC0000 and its WRAM is 160 KB at 0x21010000, contiguous with it. The efuse of the part fitted here reports package 0 (QFN40), flash 2 (4 MB), psram_info 0 (NO) and version 0, so this die cannot drive PSRAM at all -- it is not a board with an unfitted chip, it is a part with no support for one. The SDK nevertheless ships a PSRAM driver and the linker template describes a ram_psram region of CONFIG_PSRAM_LENGTH, 4 MB by default, because both are shared across the family."
  consequence: "The heap is the OCRAM remainder plus the WRAM remainder, and the WRAM reservation is CONFIG_WRAM_LENGTH, 64 KB when Wi-Fi is not linked, of which 32 KB is registered as a heap. Enabling CONFIG_PSRAM is not an option on this part: board_psram_x8_init() reads the same efuse field and spins in a while(1) when it is zero, before the console exists. Memory work therefore has to spend less rather than add more, which puts the desktop's screen buffers and boot-time fragmentation in scope and rules PSRAM out permanently for this board. The desktop port reports no external RAM to System Monitor rather than a zero."
  sources:
    - "Bouffalo SDK 2.3.36, drivers/lhal/include/bflb_efuse.h: bflb_efuse_device_info_type, the psram_info field and its psram_info_name"
    - "Bouffalo SDK 2.3.36, bsp/board/bl616dk/board_flash_psram.c: the psram_info == 0 test and its while(1), then psram_winbond_default_init() through the PSRAMB clock and GPIO setup"
    - "Bouffalo SDK 2.3.36, drivers/lhal/config/bl616/bl616_memorymap.h: BL616_OCRAM_BASE 0x20FC0000 + 320 * 1024, BL616_WRAM_BASE 0x21010000 + 160 * 1024"
    - "Bouffalo SDK 2.3.36, bsp/board/bl616dk/bl616_common.ld.in: CONFIG_WRAM_LENGTH and CONFIG_RAM_LENGTH (320K + 160K - CONFIG_WRAM_LENGTH), ram_psram at CONFIG_PSRAM_ADDRESS"
    - "This board: the psram command's read of the efuse (core-log entry 51)"
  verification: "Read on the board on 2026-10-27 through the psram command, which prints the efuse fields and configures nothing: package 0 QFN40, flash 2 4MB, psram 0 NO, version 0. The SDK sources above are read from the pinned 2.3.36 tree. Revised 2026-10-27 (core-log entry 51): the PSRAM half moved from inference to a measured efuse read, which shows the die has no support rather than that a chip is absent."

- record_id: BL6-003
  kind: SOC
  topic_id: BL6
  title: "The memory manager is mm.h over TLSF, with free, largest-block and low-water queries"
  status: VERIFIED
  verified_date: 2026-10-11
  statement: "In SDK 2.3.36 allocation goes through components/mm: mm.h's mem_manager_t g_mem_manager holds up to CONFIG_MM_HEAP_COUNT (8) mm_heap_t entries, each with a heap_id, name, start and end address, total_size and is_active flag, and kmalloc(size, flags), krealloc() and kfree() serve them. The backend is still TLSF (MEM_TLSF_EN, tlsf/tlsf_allocator.c). bsp/board/bl616dk/board.c registers two TLSF heaps, OCRAM from __HeapBase and WRAM from _heap_wifi_start. kfree_size(heap_id) and kmax_free_size(heap_id) return the free bytes and the largest free block, heap_id 0 meaning every active heap, and take the mm lock themselves. kmin_free_size() returns the lowest free figure reached, tracked on every allocation when CONFIG_MM_ENABLE_MIN_FREE_TRACKING is set, which defconfig does; kmin_free_size_reset() restarts it. mm_lock_save() is weak and defaults to bflb_irq_save(). The fork's mem.h, g_kmemheap and pfree_size() do not exist in 2.3.36."
  consequence: "ports/bl616/tang_heap.c's tang_heap_info() sums total_size over the active heaps under mm_lock_save() and reads kfree_size(0) and kmax_free_size(0) after releasing it. ports/bl616/td_desktop_bl616.c gives System Monitor kfree_size(0), the SDK's own kmin_free_size() and tang_heap_info()'s total; on the fork it kept a minimum of its own samples, while the SDK's low-water mark covers every allocation. `ble` (ports/bl616/tang_ble.c) prints free heap, the total and the largest block."
  sources:
    - "Bouffalo SDK 2.3.36, components/mm/mm.h: mm_heap_t, mem_manager_t g_mem_manager, kmalloc, krealloc, kfree_size, kmax_free_size, kmin_free_size, kmin_free_size_reset, mm_lock_save; components/mm/tlsf/tlsf_allocator.c"
    - "Bouffalo SDK 2.3.36, bsp/board/bl616dk/board.c lines 388-389: the OCRAM and WRAM heap registrations"
    - "This project's defconfig line 25 (CONFIG_MM_ENABLE_MIN_FREE_TRACKING=y), ports/bl616/tang_heap.c tang_heap_info(), ports/bl616/td_desktop_bl616.c lines 225-252, ports/bl616/tang_ble.c"
  verification: "Read from SDK 2.3.36 and this project on 2026-10-11. On the board, `ble` on 2.3.36 printed '79604 bytes free of 121720, largest block 29504' (core-log entry 27), so kfree_size(0), kmax_free_size(0) and the summed total return plausible values. System Monitor's readings, the low-water figure among them, have not been confirmed on screen. Revised 2026-10-11 (core-log entry 41): replaced the fork's mem.h and g_kmemheap API with 2.3.36's mm.h, its two heaps and its own low-water tracking."

- record_id: BL6-004
  kind: SOC
  topic_id: BL6
  title: "FreeRTOS's own heap queries do not exist in this build"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "xPortGetFreeHeapSize() and xPortGetMinimumEverFreeHeapSize() are declared in FreeRTOS's portable.h and defined in heap_1.c and heap_5.c, but are not present in this firmware: the SDK allocates through TLSF, and the FreeRTOS heap implementations are not linked."
  consequence: "Reaching for the familiar FreeRTOS heap API fails at link time, not at runtime. Use mem.h's kfree_size() and g_kmemheap instead; see BL6-003."
  sources:
    - "Link error on this project's build: 'undefined reference to xPortGetFreeHeapSize' and '... xPortGetMinimumEverFreeHeapSize' from ports/bl616/td_desktop_bl616.c"
    - "Bouffalo SDK, components/os/freertos/include/portable.h and portable/MemMang/heap_5.c: the declarations and heap_5 definitions"
  verification: "Observed directly as a build failure, then resolved by switching to mem.h."

- record_id: BL6-005
  kind: SOC
  topic_id: BL6
  title: "An always-on RTC counter exists, but it is a counter, not a clock"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "The BL616's HBN (always-on) domain provides HBN_Enable_RTC_Counter(), HBN_Clear_RTC_Counter(), HBN_Set_RTC_Timer() and HBN_Get_RTC_Timer_Val(), the last reading HBN_RTC_TIME_H with a latch. The 32 kHz source is selectable among HBN_32K_RC (internal RC), HBN_32K_XTAL (external crystal) and HBN_32K_DIG. There is no calendar and no battery."
  consequence: "It can measure elapsed time independently of the CPU clock and would plausibly survive a soft reset, but a wall clock still has to be told the time once per power-up, so this project does not use it: the desktop clock is the UTC of the DS3231 on the USB-A I2C bus (BRD-011), kept by ports/bl616/tang_clock.c as an offset from bflb_mtimer_get_time_ms(). Whether this board fits a 32.768 kHz crystal is not established."
  sources:
    - "Bouffalo SDK, drivers/soc/bl616/std/include/bl616_hbn.h: the RTC counter and timer prototypes, and the HBN_32K_* type definitions"
    - "Bouffalo SDK, drivers/soc/bl616/std/src/bl616_hbn.c line 1781: the implementation of HBN_Get_RTC_Timer_Val"
  verification: "Read from the SDK, including the implementation. Not exercised on hardware: no command reads the counter yet. Revised 2026-10-18 (core-log entry 2): the consequence no longer says the board reports no clock; the desktop clock comes from the PMOD I2C RTC. Revised 2026-10-23 (core-log entry 23): that RTC is now on the USB-A I2C bus."

- record_id: BL6-006
  kind: SOC
  topic_id: BL6
  title: "The CPU clock is readable through bflb_clk_get_system_clock"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "bflb_clk_get_system_clock(BFLB_SYSTEM_CPU_CLK) returns the CPU clock in Hz; BFLB_SYSTEM_CPU_CLK is defined as 1."
  consequence: "ports/bl616/td_desktop_bl616.c converts it to MHz for System Monitor's CPU figure."
  sources:
    - "Bouffalo SDK, drivers/lhal/include/bflb_clock.h: '#define BFLB_SYSTEM_CPU_CLK 1' and 'uint32_t bflb_clk_get_system_clock(uint8_t type)'"
  verification: "Resolves and links in this build. The value it returns has not been read on hardware."

- record_id: BL6-007
  kind: SOC
  topic_id: BL6
  title: "bflb_uart_putchar is CPU-bound per byte, so it cannot keep a fast UART busy"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "bflb_uart_putchar() in the Bouffalo SDK's lhal driver calls bflb_mtimer_get_time_ms() once before every byte to start its 100 ms full-FIFO timeout, then polls UART_FIFO_CONFIG_1's TX free count and writes UART_FIFO_WDATA. On this board that made each byte cost about 7.5 us of CPU, so a loop of putchar calls sent about 133 KB/s regardless of the configured rate -- below even 2 Mbaud's 200 KB/s line rate, and well under 5 Mbaud's 500 KB/s. Reading the free count (UART_TX_FIFO_CNT_MASK, shift 0) once and writing that many bytes, consulting the clock only while the FIFO is full, sends at the wire rate."
  consequence: "ports/bl616/tang_fpga_uart.c's uart_write fills the FIFO directly with the same 100 ms timeout, which every frame to the core goes through. It was found because a CD-quality stream to the Phosphor core (176 KB/s) underran for 2.2 s of a 4 s track; afterwards the same track streamed in real time with zero underruns, and nesload and the desk layer run at their full line rate too."
  sources:
    - "Bouffalo SDK, drivers/lhal/src/bflb_uart.c: bflb_uart_putchar()"
    - "Bouffalo SDK, drivers/lhal/include/hardware/uart_reg.h: UART_FIFO_CONFIG_1_OFFSET, UART_FIFO_WDATA_OFFSET, UART_TX_FIFO_CNT_MASK"
  verification: "Measured on this board on 2026-10-05 with timers around the send: 692 frames of 1036 bytes took 5364 ms through putchar at 5 Mbaud, and 1394 ms (about 2.0 ms a frame, the wire rate) through the FIFO fill, the stream then paced by the core's acknowledgements. Castlevania's ROM load and the desktop were re-tested on the new path and pass."

- record_id: BL6-008
  kind: TOOLCHAIN
  topic_id: BL6
  title: "The SDK's fatal paths end silently, so tang_crash.c takes them over"
  status: VERIFIED
  verified_date: 2026-10-11
  statement: "In Bouffalo SDK 2.3.36: exception_entry(uintptr_t *regs) (drivers/soc/bl616/std/startup/interrupt.c line 120) prints mcause, mepc and mtval with printf and, for anything but an environment call (causes 8 and 11), loops in while(1); it is not weak. vector.S calls it with a register frame, but the FreeRTOS trap handler (portASM.S line 454) calls it with a0 holding the masked mcause. vAssertCalled(), vApplicationStackOverflowHook() and vApplicationMallocFailedHook() in components/os/freertos/freertos_port.c are weak; they print and call abort(), where the fork's spun. bflb_device_get_by_name() asserts through LHAL_PARAM_ASSERT on a name it does not know, where the fork returned NULL. kmalloc() returns NULL on failure with no assert or spin: pvPortMalloc (heap_3) calls kmalloc(size, MM_FLAG_HEAP_OCRAM_0) and then the malloc-failed hook, and newlib's malloc (components/libc/newlib/port_memory.c line 75) calls kmalloc(size, MM_FLAG_ALIGN_CACHE). The Bluetooth controller library's platform_reset() is still defined in arch_main.c.obj of libbtblecontroller_bl616_ble1m10s1bredr0.a and called from ke_mem.c.obj on a controller-heap failure; on the fork it cleared MIE, stored its error code and, unless the code was 0xC3C3C3C3 or 0xA5A5A5A5, jumped to address 0. printf goes to a UART this board does not expose. On the fork, bflb_malloc and its siblings (components/mm/tlsf/bflb_tlsf.c) also spun with interrupts off on any failed allocation."
  consequence: "On this board each of these ends with no output; on the fork a crash, an assert, an out-of-memory and a controller allocation failure all looked like the same freeze, with HDMI stopped, Bluetooth dropped, USB still enumerated and the console silent. ports/bl616/tang_crash.c takes over exception_entry and platform_reset with the linker's --wrap (CMakeLists.txt line 142). It passes environment calls and the two benign platform_reset codes through, and records no callee register when the argument equals the masked mcause, so portASM.S's call is not read as a frame. It defines vAssertCalled, the stack-overflow hook, an empty malloc-failed hook and a tick hook that records watchdog starvation, so each records and resets (FLS-003). Its watchdog lookup uses BFLB_NAME_WDT ('watchdog0' in 2.3.36, 'watchdog' on the fork). A failed allocation is no longer fatal: it returns NULL and is counted (BL6-009)."
  sources:
    - "Bouffalo SDK 2.3.36: drivers/soc/bl616/std/startup/interrupt.c line 120 exception_entry(); drivers/soc/bl616/std/startup/vector.S line 271; components/os/freertos/portable/GCC/RISC-V/common/portASM.S line 454; components/os/freertos/freertos_port.c; components/libc/newlib/port_memory.c line 75; components/mm/mm.h kmalloc"
    - "Bouffalo SDK 2.3.36, libbtblecontroller_bl616_ble1m10s1bredr0.a symbols: platform_reset defined in arch_main.c.obj, referenced from ke_mem.c.obj"
    - "Bouffalo SDK 7f44f9e: components/mm/tlsf/bflb_tlsf.c TLSF_MALLOC_ASSERT; disassembly of platform_reset and btble_ke_malloc in that build's tinytang_bl616.elf, 2026-10-05"
    - "This project's ports/bl616/tang_crash.c, CMakeLists.txt lines 142-143, FreeRTOSConfig.h (configCHECK_FOR_STACK_OVERFLOW 2, configUSE_MALLOC_FAILED_HOOK 1)"
  verification: "On the fork, `crash test trap` was recorded with the right PC after the wrap, and three reproductions of the cartridge-script freeze with Bluetooth connected left no record with every other path instrumented, the TLSF signature (core-log entry 34 of the archived log). On 2.3.36 the recorder, with its masked-mcause guard, recorded the boot fault that the unknown watchdog name's assert caused (core-log entries 23, 26 and 27). The 2.3.36 hooks and allocator were read from source on 2026-10-11; platform_reset's behaviour there rests on the unchanged symbol and caller, not a fresh disassembly. Revised 2026-10-11 (core-log entry 41): moved the record from the fork to 2.3.36, where the hooks abort, allocation failure returns NULL, the trap handler passes mcause and an unknown device name asserts."

- record_id: BL6-009
  kind: TOOLCHAIN
  topic_id: BL6
  title: "Allocation failure returns NULL; the core loader leaked 4 KB per load"
  status: VERIFIED
  verified_date: 2026-10-11
  statement: "In SDK 2.3.36 kmalloc and krealloc return NULL on failure (BL6-008). The linker wraps them (CMakeLists.txt line 143) with the versions in ports/bl616/tang_heap.c, which call the SDK's and, when a non-zero request is refused, record the count, size, task and caller under bflb_irq_save; krealloc(NULL, n) is handled as kmalloc(n, MM_FLAG_HEAP_ANY) so its refusal is recorded once, and a krealloc its own heap refuses is retried in any heap and the block moved (BL6-010). The allocation, its locking and the heap accounting stay in the SDK. On the fork the same file replaced bflb_malloc, bflb_calloc, bflb_realloc and bflb_malloc_align, whose failure spun with interrupts off. vApplicationMallocFailedHook is empty. fpga_program() in tang_jtag_programmer.c allocated a 4096-byte fbuf_cached before choosing between its two paths, and only the disabled slow path used and freed it, so the compiled fast path leaked 4 KB on every tangload; it is now allocated only on the slow path. TinyDesk Shell asks for a 32 KB stack for each `tdsh run` script (TDSH_SCRIPT_TASK_STACK); CMakeLists.txt passes -DTDSH_SCRIPT_TASK_STACK=16384, and the port caps worker stacks at 16 KB (BL616_WORKER_STACK_MAX in tdsh_platform_bl616.c), the shell task's own size."
  consequence: "With the Bluetooth stack up, each core load cost 4 KB of a heap of about 125 KB until a load could not get even its 4 KB buffer, and a script's 32 KB stack failed sooner; under the fork's allocator either froze the board with interrupts off (BL6-008). Now the buffer is allocated only on the path that frees it, a refused allocation makes the command fail and is counted, and `ble` and `crash` report free heap, the largest free block and refusals. The cap leaves a cartridge script 5.6 KB of stack spare; an overflow would be recorded by the stack-overflow hook (BL6-008)."
  sources:
    - "Bouffalo SDK 2.3.36: components/mm/mm.h kmalloc, krealloc, MM_FLAG_HEAP_ANY"
    - "Bouffalo SDK 7f44f9e: components/mm/tlsf/bflb_tlsf.c and tlsf.h (tlsf_walk_pool, tlsf_get_pool)"
    - "This project's CMakeLists.txt lines 69 and 143, ports/bl616/tang_heap.c, ports/bl616/tang_jtag_programmer.c fpga_program() lines 1044-1086, ports/bl616/tdsh_platform_bl616.c lines 89 and 143"
    - "third_party/tinydesk-shell/include/tdsh.h TDSH_SCRIPT_TASK_STACK and src/core/tdsh_script.c"
  verification: "On 2026-10-05, on the fork, with both Bluetooth devices connected and the mouse moving, the build with the wraps and the cap loaded Castlevania; free heap then fell 4.1 KB per run and the third run's 4096-byte buffer was refused, the command failing without a freeze. With the leak fixed, seven runs, two of them after a desktop session, left free heap at 64,704 B and the largest block at 40,536 B every time, with the script using 10,728 of 16,384 bytes of stack (core-log entry 35 of the archived log). Revised 2026-10-11 (core-log entry 41): on 2.3.36 the wraps moved to kmalloc and krealloc and only record, and the stack size became a build definition; a refused allocation on 2.3.36 has not been observed on hardware, so that path rests on source. Revised 2026-10-12 (core-log entry 42): `crash` on 2.3.36 recorded refused allocations on hardware on 2026-10-11 (BL6-010), and the krealloc wrap now also moves a block to another heap."

- record_id: BL6-010
  kind: TOOLCHAIN
  topic_id: BL6
  title: "Two heaps: krealloc and task stacks could not use the WRAM heap"
  status: VERIFIED
  verified_date: 2026-10-22
  statement: "Bouffalo SDK 2.3.36's bl616dk board.c registers two TLSF heaps: OCRAM from __HeapBase to __HeapLimit (line 388) and WRAM at _heap_wifi_start, _heap_wifi_size 0x8000 (line 389), and MM_FLAG_HEAP_ANY tries OCRAM, PSRAM, then WRAM (any_alloc_order, line 41). krealloc (components/mm/mm.c line 631) finds the heap holding the pointer (mm_find_heap_by_addr, line 670) and reallocates only there, with no fallback to another heap. pvPortMalloc (components/os/freertos/portable/MemMang/heap_3.c line 66) allocates with MM_FLAG_HEAP_OCRAM_0, so every FreeRTOS task stack, a `tdsh run` script worker's 16 KB included, must come from OCRAM. newlib's realloc and TinyDesk Shell's tdsh_realloc both reach krealloc. A script's line table starts at 64 entries of 8 B and doubles (third_party/tinydesk-shell/src/core/tdsh_script.c line 189); for a script of more than 64 lines the 128-entry table plus tdsh's 32 B allocation header is a 1,056 B krealloc. ports/bl616/tang_heap.c now retries a refused krealloc with kmalloc(size, MM_FLAG_HEAP_ANY), copies min(kmalloc_size(ptr), size) bytes and frees the old block, recording the refusal only when that also fails. The HCI trace buffer in ports/bl616/tang_ble_trace.c was a static 16 KB array in .bss, which comes out of OCRAM; `bletrace clear` now allocates it, `bletrace free` returns it, and the monitor hook records nothing while no buffer exists, the pointer being published and withdrawn under bflb_irq_save. The linker also wraps pvPortMalloc (CMakeLists.txt line 146) with __wrap_pvPortMalloc in tang_heap.c, heap_3's version with MM_FLAG_HEAP_ANY: under vTaskSuspendAll it allocates from OCRAM first and WRAM after, records a refusal and calls the malloc-failed hook; vPortFree's kfree finds either heap by address. Its callers in this image are xTaskCreate, xQueueGenericCreate, xTimerCreate, usb_osal_malloc, usb_osal_timer_create and the Bluetooth controller's btblecontroller_malloc."
  consequence: "Free memory alone does not say an allocation will succeed: a refusal can leave the other heap untouched, and `crash` reports a largest free block across both heaps. scripts/phosphor.tdsh has 94 lines, so its line table grew to 128 entries and was refused while WRAM was free; the script then returned with no output and the Phosphor core was never loaded, which is how the visualizer appeared not to load. Shorter scripts such as boot.tdsh (72 lines) succeeded or failed with the heap's state. With the fallback the launcher runs. Removing the static trace buffer moved __HeapBase from 0x63010b18 to 0x6300cb18 and raised the reported heap from 121,720 B to 138,104 B. Launched from the desktop's menu with only the Terminal open, a script's 16,384 B worker stack was refused (pvPortMalloc, task tdsh) and the Terminal printed 'tdsh: failed to start script worker (-1)'; the largest free block was then 29,504 B, the idle WRAM heap, which the SDK's pvPortMalloc cannot use. The old SDK fork had one heap of 135,536 B, which is why the same launch worked on it (TDSH-008). With the pvPortMalloc wrap the launch starts. Any task or queue, the Bluetooth controller's allocations included, may now land in WRAM once OCRAM cannot serve it, where before it failed. The remaining exposure is a script the desktop starts: no desktop path runs one any more, because the open handler that did was removed on 2026-10-22 (core-log entry 15), and the Phosphor Load button and the TinyNES app's Library tab load in-process."
  sources:
    - "Bouffalo SDK 2.3.36: bsp/board/bl616dk/board.c lines 41, 388-389 and 461; components/mm/mm.c krealloc line 631 and kmalloc_size; components/os/freertos/portable/MemMang/heap_3.c line 66; components/libc/newlib/port_memory.c _realloc_r"
    - "third_party/tinydesk-shell/src/core/tdsh_script.c lines 184-189 and src/core/tdsh_core.c tdsh_realloc and tdsh_alloc_header_t"
    - "This project's ports/bl616/tang_heap.c __wrap_krealloc and __wrap_pvPortMalloc, CMakeLists.txt line 146, ports/bl616/tang_ble_trace.c, scripts/phosphor.tdsh; the BL616 ELF's __HeapBase, __HeapLimit, _heap_wifi_size and the callers of __wrap_pvPortMalloc in its disassembly"
  verification: "On 2026-10-11, on firmware 6715393-dirty.a597e26, `tdsh run /scripts/phosphor.tdsh` printed nothing, `phosphor peek 0x04` read the desktop core's ABI 0x00010001 and `crash` recorded one refused allocation, 1056 bytes for task tdsh_script. With the krealloc fallback (dfc13d1-dirty.07c32e8) the same command loaded the Phosphor core, peek 0x04 read ABI 0x0001000a and 0xac read 0xb, with no refusal recorded. On dfc13d1-dirty.ea4fc91, which adds the on-demand trace buffer, the launcher ran again over USB with no refusal, `bletrace clear` lowered free heap from 79,128 B to 62,736 B and `bletrace free` restored it, and on 2026-10-12 `phosphor play` played Fleetwood Mac - Landslide with 0 underruns while the user watched the oscilloscope visualizer on screen and reported it working. The desktop-menu refusal was read from `crash` (16,384 B, task tdsh, caller resolved to pvPortMalloc in heap_3.c) and the Terminal's free-heap line, 61,224 B free of 138,104 B, largest block 29,504 B. The 32 B header is the size of tdsh_alloc_header_t, a union with max_align_t, on this target. Revised 2026-10-12 (core-log entry 43): with the pvPortMalloc wrap, firmware b405c3a-dirty.547ec23 booted with no refusal recorded, and the user launched phosphor.tdsh from the desktop's menu and reported that it works; which heap the worker stack came from was not read. Revised 2026-10-21 (core-log entry 8): the line-table refusal recurred with the desktop open, on a Phosphor app Load that ran /root/scripts/phosphor.tdsh; Shell v0.1.5 returned status 2 in silence and v0.1.6 named the file and line, and the krealloc and pvPortMalloc fallbacks did not save it. Loading no longer depends on the shell: tang_core_load(), declared in ports/bl616/tang_core_load.h and implemented beside cmd_tangload in tdsh_tang_flash.c, is the whole tangload sequence, and the Phosphor app calls it in-process, so no worker, script or line table stands between the click and the FPGA. A script launched from the desktop can still be refused the same way. Revised 2026-10-22 (core-log entry 14): the refusal recurred on the TinyNES app's Library tab, which still started a game with `FILE=...; tdsh run /root/scripts/open/nes.tdsh`; `tang` reported one refused allocation of 109 bytes for task `tdsh_script` and the shell printed its line-table message, so the adaptive 16,384 to 14,336 to 12,288 stack fallback in `ports/bl616/tdsh_platform_bl616.c` had turned a refused stack into a refused line table rather than removing either. The Library now loads in-process: `ports/bl616/tang_ae350_run.h` declares `tang_ae350_run()`, which is the whole of `ae350run` taking resolved FatFS paths, `cmd_ae350run` resolves its arguments and calls it, and the app runs the core load, the player and the desktop reload in its own 8 KiB task with no worker and no line table. Revised 2026-10-22 (core-log entry 15): the open-handler rule that ran `<home>/scripts/open/<ext>.tdsh` for a double-clicked file was carried patch 0002 and is now replaced by a smaller one that makes the Editor refuse a `.nes`, so nothing started from the desktop runs a script at all."

- record_id: BL6-011
  kind: TOOLCHAIN
  topic_id: BL6
  title: "UART1 divides 40 MHz by a whole number: 2, 5 and 10 Mbaud are exact, 12 and 16 are not"
  status: VERIFIED
  verified_date: 2026-11-17
  statement: "Bouffalo SDK 2.3.36's bl616dk board.c selects the UART clock with GLB_Set_UART_CLK(ENABLE, HBN_UART_CLK_XCLK, 0), the 40 MHz crystal, and bflb_uart_init (drivers/lhal/src/bflb_uart.c line 28) sets div = (clock * 10 / baudrate + 5) / 10 and writes div - 1 to UART_BIT_PRD for both directions. The rates it makes exactly are 40 MHz over n: 2 Mbaud at 20, 5 at 8, 6.67 at 6, 8 at 5, 10 at 4 and 13.3 at 3. A request for 12 or 16 Mbaud rounds to a divider of 3 and runs at 13.3."
  consequence: "The earlier `fpgabaud` offered 12 and 16 Mbaud as if exact; both ran at 13.3. A core that times bits on the board's 50 MHz crystal shares only 2, 5 and 10 Mbaud (and 2.5) as whole numbers with this end, which is why desktop ABI 1.10 offers those three (TDESK-023). Moving UART1 to a faster source would also move uart0, the SDK console."
  sources:
    - "Bouffalo SDK 2.3.36: bsp/board/bl616dk/board.c lines 93 and 182; drivers/lhal/src/bflb_uart.c lines 20-39 and 515-516"
  verification: "Read from the SDK source; 10 Mbaud measured at its wire rate on the board on 2026-11-17 (TDESK-023), 992 KB/s of the 1,000 KB/s ten-bit characters allow."

- record_id: BL6-012
  kind: TOOLCHAIN
  topic_id: BL6
  title: "Where the RAM goes, and the 45-75 KB given back to the heap on 2026-11-18"
  status: VERIFIED
  verified_date: 2026-11-18
  statement: "The heap is what static RAM leaves (BL6-010), so static RAM is now measured from each build's link map with tools/ram_report.py, which counts only input sections placed in the RAM output sections (ram_data, ram_bss, ram_noinit and the TCM and no-cache data), not the discarded ones a raw map search also finds. Before this change the ordinary build held 325,330 bytes of static RAM; the largest users were TinyDesk's two 80x45 screen buffers (s_front, s_back, 28,808 bytes each) and its terminal (s_term, 8,624), the desk mirror's VT parser and HDMI shadow (tang_osd_desk.c s_vt 15,828 and s_shadow 14,400), the Terminal app's VT (15,828), the widget pool (10,752), the shell session (8,332) and the bridge's output (8,192). Moved to the heap for the operation that needs them: the updater's two sectors (tang_fw_update.c, allocated at open, freed at close, kept through the commit), the AE350 load block (8 KB, per tang_ae350_run), tangput's and tangget's sector (4 KB per command), the JTAG programmer's block (4 KB per fpga_program, a marked wrapper in the vendored file), Phosphor's duration header (4 KB per read), btscan's results (4 KB per scan), and the Gutenberg app's lists and page tables (13.2 KB while its window is open); the BLE diagnostic log ring went from 64 to 32 lines. The log viewer's 6.4 KB ring was left: it is TinyDesk's running system log, filled whether its window is open or not. The ordinary build fell to 280,366 bytes (-44,964). In the Classic build the SDK's default A2DP sink and AVRCP held 24,830 bytes (avdtp's 18,432-byte memory pool, a2dp, avrcp), dropped with CONFIG_BT_A2DP=n CONFIG_BT_AVRCP=n because the stack initialises them only when enabled; that build fell from 354,610 to 280,087 bytes (-74,523)."
  consequence: "The Classic build's heap rose from 76,552 bytes, 42,828 free at boot and 20,204 free with the radio up and the K06 connected, at which point the desktop would not start, to 151,112 bytes with 95,468 free after the radio started at boot; the desktop runs on it with about 76 KB in use. A failed allocation in each moved path refuses that operation with a message instead of failing silently later. The large remaining users are the desktop's four copies of the screen (TinyDesk's two buffers, the mirror's VT and shadow, about 88 KB), the next candidates for a measured proposal. Revised 2026-11-18 (core-log entry 53): the mirror's VT and shadow and the Terminal's VT left static RAM; see BL6-013."
  sources:
    - "`tools/ram_report.py`; `ports/bl616/tang_fw_update.c`, `tang_fpga_uart.c`, `tdsh_tang_flash.c`, `tang_jtag_glue.h`, `tang_jtag_programmer.c`, `phosphor/td_phosphor_app.cpp`, `td_gutenberg_app.cpp`, `tang_ble.c`; Bouffalo SDK 2.3.36 blestack/src/host/l2cap_br.c (A2DP and AVRCP initialised under IS_ENABLED)"
    - "Records BL6-010 (the two heaps), BLE-020 (the Classic build)"
  verification: "Link maps of both builds before and after, compared by ram_report.py; host tests 52 of 52; on the board on 2026-11-18 (core-log entry 52), Classic firmware 8ceef48-dirty.ee04aee: crash and ble reported the heap above, and the operator started the desktop and opened TinyGutenberg, reported all passing, and read about 76 KB in use and a 62 KB figure for its peak on System Monitor. A game-core load and a TinyNES AE350 run on this firmware were suggested but not confirmed separately."

- record_id: BL6-013
  kind: TOOLCHAIN
  topic_id: BL6
  title: "TinyDesk draws the desk layer from cells, and three screen copies left static RAM on 2026-11-18"
  status: VERIFIED
  verified_date: 2026-11-18
  statement: "Before this change the desktop reached the HDMI layer as TinyDesk composed its screen (s_back), diffed it against its record (s_front) and wrote ANSI to the HAL; tang_osd_desk.c parsed that ANSI back into cells with a td_vterm_t (15,828 bytes), diffed those against its own shadow of the core (14,400 bytes) and sent cell frames. TinyDesk patch 0005 (third_party/patches/tinydesk/0005-local-display.patch) adds td_set_local_display(): with a local display TinyDesk takes the display's size without asking a terminal, writes nothing to the HAL, brackets composition with the port's lock, calls the port's frame callback after each changed frame, and leaves s_front to the port as its record of what the display shows (td_display_screen, td_display_shown); a full redraw invalidates that record, and the terminal resync after input silence does not apply. tang_osd_desk_local_begin() supplies the display while the layer is on; the desk task then diffs TinyDesk's screen, with the pointer drawn over it, against s_front and sends the spans, mapping colours as the emulator did (bold brightens a system colour, reverse swaps, a code point past U+FFFF is '?'). It reads a row under the frame lock, sends it under the link lock and records it under the frame lock again, never holding both, so a desktop app that talks to the core while drawing cannot deadlock it; a busy link sends nothing and loses nothing. The console's emulator and shadow are a heap block that exists only while the console is on the layer: freed when the desktop takes the layer, reallocated blank when it quits, and freed when the layer goes off. Patch 0005 also makes TinyDesk's terminal count TD_SCREENS (default 2); this port builds 1, dropping the second screen's 4,312-byte term_t. Patch 0006 adds TD_TERMINAL_KEEP_SCREEN (default 1); this port builds 0, so the Terminal app's td_vterm_t is allocated when its window or another window's view of it opens and freed when the last closes, while the shell keeps running and its output in between is drained and dropped, the reopened window saying so on its first line."
  consequence: "Static RAM fell by 50,005 bytes on both builds (ordinary 280,366 to 230,361; Classic 280,087 to 230,082), and the Classic build's heap rose from 151,112 to 201,112 bytes. A Terminal window reopened after closing starts empty. The console's escape-sequence path is unchanged when the layer is off and the desktop draws to the USB console."
  sources:
    - "`third_party/patches/tinydesk/0005-local-display.patch`, `0006-terminal-screen-on-demand.patch` (tests/test_local_display.c, 24 checks); `ports/bl616/tang_osd_desk.c`, `tang_osd_desk_local.h`, `td_desktop_bl616.c`; `CMakeLists.txt` (TD_SCREENS=1, TD_TERMINAL_KEEP_SCREEN=0); `tools/tests/tb_osd_desk.c`"
    - "Records BL6-012 (the earlier cleanup), BL6-010 (the two heaps)"
  verification: "TinyDesk's suite 34 of 34 at the defaults and with TD_TERMINAL_KEEP_SCREEN=0, and 33 of 34 with TD_SCREENS=1 added, the one failure being test_screens, whose second screen a one-terminal build refuses to attach by design; the desk layer's host test 130 checks, its local-mode checks failing under four mutations (the record not updated, a busy link ignored, the console not reopened, reverse dropped); host tests 52 of 52; link maps compared by tools/ram_report.py. On the board on 2026-11-18 (core-log entry 53), Classic firmware e83b1d5-dirty.0f7e1dc: ble status read 201,112 bytes of heap, 114,448 free with the radio up and the K06 connected, against 95,468 before; the operator ran the desktop, the Terminal close-and-reopen, the hide and show, and the return to the console, reported all passing, and read 125 KB free and a 95 KB peak on System Monitor."

- record_id: USB-001
  kind: USB
  topic_id: USB
  title: "The CDC console negotiates USB 2.0 High Speed, 480 Mbps"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The firmware's CDC device enumerates at High Speed. The kernel reports the two CDC interfaces at 480M, and the build sets CONFIG_USB_HS, which makes CDC_MAX_MPS 512 - a bulk packet size legal only at High Speed."
  consequence: "Frame rate and transfer size for anything streamed over the console (the desktop's ANSI output, tool uploads) are bounded by USB and not by the serial framing. The desktop's redraws over this link are far cheaper than they would be over a UART."
  sources:
    - "lsusb -t on this workstation: 'Port 004: Dev NNN, If 0, Class=Communications, Driver=cdc_acm, 480M' and the paired CDC Data interface, also 480M"
    - "Bouffalo SDK, components/usb/cherryusb/CMakeLists.txt: if(CONFIG_USB_HS) sdk_add_compile_definitions(-DCONFIG_USB_HS)"
    - "This project's ports/bl616/usb_cdc_bl616.c: '#ifdef CONFIG_USB_HS #define CDC_MAX_MPS 512'"
  verification: "Measured on the wire with lsusb, not inferred from configuration."

- record_id: USB-002
  kind: USB
  topic_id: USB
  title: "No role signal follows the cable; the ID bit tracks forced configuration"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "Across a swap of the OTG cable from a PC to a keyboard and back, including a period with nothing attached, OTG_CSR's USB_ID_HOV_POV, USB_CROLE_HOV_POV, USB_VBUS_VLD_HOV, USB_A_SESS_VLD and USB_B_SESS_VLD_POV never changed. Only the speed field moved, from high to full and back, which tracks the link rather than the attachment. In device mode USB_ID reads 1 and in host mode it reads 0, following the PDS_REG_USB_IDDIG bit that the host bring-up clears."
  consequence: "Role detection cannot be built on the OTG block's status. Use the device stack's own enumeration events instead - see USB-006. Ports/bl616/tang_usbwatch.c and tang_usbstat.c are the instruments."
  sources:
    - "This project's /usbrole.log, produced by usbwatch 0.1.3: 'go_host', 'probe start, budget 60s', then the same csr=000e0010 pds=00000003 repeated, then 'probe result: host: nothing enumerated in 60s'"
    - "Bouffalo SDK, drivers/lhal/src/bflb_usb_v2.c usb_hc_low_level_init(): 'enable device-A for host' by clearing PDS_REG_USB_IDDIG"
  verification: "Measured on this board by moving the cable with a probe running, twice; the second run added the DRVBUS_POL phase and the timestamps."

- record_id: USB-003
  kind: USB
  topic_id: USB
  title: "The OTG connector does not source VBUS, so it cannot host"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "With the port switched to host, the SDK's host bring-up runs and requests power - OTG_CSR ends with USB_A_BUS_REQ_HOV set and USB_A_BUS_DROP_HOV clear - but no power appears on the connector. A device that visibly reacts to power stayed dark through a full 60-second window, and the OTG status never changed. Flipping PDS_REG_USB_DRVBUS_POL, which the SDK defines and never writes anywhere, made no difference. It is not a rail that is always live either: in device mode, with no PC attached, a device gets nothing, which is correct for a peripheral and shows the port's VBUS is switched rather than shared with the board's supply."
  consequence: "No keyboard, gamepad or storage device can be hosted on this connector. The role switching in ports/bl616/tang_usb_role.c works; there is no hardware behind the host half. The practical workaround for powering a device would be a self-powered hub in the port, which is untested."
  sources:
    - "This project's /usbrole.log: 'phase 1: DRVBUS_POL=0, csr=000e0010 pds=00000003', 'phase 2: DRVBUS_POL=1, pds=00000013', 'probe result: host: nothing enumerated in 60s'"
    - "Bouffalo SDK, drivers/lhal/src/bflb_usb_v2.c usb_hc_low_level_init(): the drop-then-request VBUS sequence"
    - "nestang, src/nestang_top.sv comment on the console138k usage: the Console has onboard SD and FPGA-side controller ports"
  verification: "Two hardware runs with the cable moved by the user, plus a separate test in device mode with no host attached. The DRVBUS_POL flip is proven to have executed by the pds value in the log."

- record_id: USB-004
  kind: USB
  topic_id: USB
  title: "The console's endpoints can be re-registered safely"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "usbd_add_endpoint() assigns into the endpoint arrays by index rather than appending, so registering the same endpoint twice overwrites rather than duplicating. usbd_deinitialize() sets g_usbd_core.intf_offset = 0 and calls usb_dc_deinit(). usbd_initialize() is just usb_dc_init()."
  consequence: "tdsh_bl616_console_init() is safe to call again after a deinit, which is what makes the way back from host mode a plain re-init in ports/bl616/tang_usb_role.c."
  sources:
    - "Bouffalo SDK, components/usb/cherryusb/core/usbd_core.c: usbd_add_endpoint(), usbd_deinitialize(), usbd_initialize()"
  verification: "Read in the SDK before relying on it, then exercised: the device-to-host-to-device sequence ran and the device stack came back up. It did not produce a working console on its own - that required USB-005's fix - so this record establishes that re-registration is legal, not that the round trip works unaided."

- record_id: USB-005
  kind: USB
  topic_id: USB
  title: "There is no host deinit; the port must be returned to device mode by hand"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The SDK provides usb_hc_low_level_init(), which initialises the PHY, attaches USBH_IRQHandler to interrupt 37, clears PDS_REG_USB_IDDIG to force A-device, and drives USB_A_BUS_DROP_HOV then USB_A_BUS_REQ_HOV to request VBUS. It provides no counterpart. usbh_deinitialize() is only usbh_hub_deinitialize(), a software teardown, so those register settings survive it."
  consequence: "Bringing the device stack back up after a host session succeeds but leaves the port insisting it is a host, and no host ever enumerates the board. The sequence that restores it is to set A_BUS_DROP, clear A_BUS_REQ and set IDDIG, leaving DRVBUS_POL as it was found; it lived in ports/bl616/tang_usb_role.c's port_back_to_device(), which core-log entry 50 removed along with the host stack, so this record is now the only place it is written down."
  sources:
    - "Bouffalo SDK, drivers/lhal/src/bflb_usb_v2.c: usb_hc_low_level_init() and the absence of any matching deinit"
    - "Bouffalo SDK, components/usb/cherryusb/core/usbh_core.c: usbh_deinitialize() calling usbh_hub_deinitialize()"
  verification: "Established the hard way: a host session left the board dark on USB even with the cable in a PC, and recovered only on a power cycle. The bit-restoring fix is in the source and the sequence now returns cleanly, though the fix itself was not separately re-measured after the port-mode change that followed."

- record_id: USB-006
  kind: USB
  topic_id: USB
  title: "CherryUSB's configured/disconnected events are the usable host-present signal"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The device stack's usbd_event_handler() receives USBD_EVENT_CONFIGURED when a host has enumerated the device and configured it, and USBD_EVENT_DISCONNECTED when the host goes away."
  consequence: "This is the signal any role switching should be built on, given USB-002. ports/bl616/usb_cdc_bl616.c already turns them into s_configured, which tdsh_bl616_console_connected() exposes."
  sources:
    - "This project's ports/bl616/usb_cdc_bl616.c: usbd_event_handler(), setting and clearing s_configured"
  verification: "In use for the whole session: the configured flag is what the console's writes are gated on and what the OSD watch reports through."

- record_id: USB-007
  kind: USB
  topic_id: USB
  title: "A CDC console write waits on the host reading, so an attached but idle computer can stall the board"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "A bulk IN packet completes only when the host issues IN tokens for it, and a Linux host does that for a CDC ACM port only while a program has the tty open and is reading. Opening the port raises DTR, which CherryUSB reports through usbd_cdc_acm_set_dtr, and closing it lowers DTR. With the board enumerated and no program reading, console_flush() in ports/bl616/usb_cdc_bl616.c waited up to a million taskYIELD() calls per 512-byte packet, then cleared the busy flag itself and started the next packet over one the hardware still held."
  consequence: "Every writer to the console waited with it, and the desktop draws through the console, so with the cable attached TinyDesk on HDMI was laggy and unresponsive, and a large burst -- opening the Terminal window -- looked like a freeze. console_flush() now sends nothing unless DTR is up, waits at most 50 ms for a packet, and leaves an untaken packet pending, dropping further output until the host reads it, whose completion clears the way. Separately, while the desk layer shows the desktop its drawing goes only to the layer's mirror and not to USB, so a computer terminal sees the shell's transcript but not the window redraws; a consequence is that the desktop is no longer visible on USB, so a tool cannot detect it from its drawing (TOOL-011) and must go by the 'desktop: starting TinyDesk' and 'desktop: exited' lines, which still reach USB."
  sources:
    - "ports/bl616/usb_cdc_bl616.c: console_flush(), usbd_cdc_acm_bulk_in() and usbd_cdc_acm_set_dtr()"
    - "Linux cdc-acm: read URBs are submitted when the tty is opened and killed when it is closed"
  verification: "On this board on 2026-10-05 the user found TinyDesk on HDMI smooth with the cable attached and nothing reading the port, where before it had been unusable; a listen-only capture while the user dragged windows and ran ls /music in the Terminal held only the transcript -- the desktop's start line, the prompt, the command, its output and 'desktop: exited' -- with no cursor positioning at all, and the console answered after the desktop exited."

- record_id: USB-008
  kind: USB
  topic_id: USB
  title: "Starting the Bluetooth radio takes the BL616's USB device down; re-asserting its clock brings it back"
  status: VERIFIED
  verified_date: 2026-10-11
  statement: "With the radio's bring-up run from the shell, the board leaves USB entirely -- no CDC and no FT2232, so nothing the device stack could report is available -- while the processor keeps running and the system stays up.  A flash breadcrumb written at each step of ble_start_ex() lands, the last one included, and the crash recorder's watchdog task keeps being fed through the whole window (about 29 s of heartbeat in one run), so the radio start completes and the CPU is alive; only the USB device is gone.  Re-asserting the USB clock with GLB_Set_USB_CLK_From_WIFIPLL(1) and re-initialising the device makes the console come back and stay: it re-enumerates as a fresh ffff:5454 device with no power cycle."
  consequence: "The BL616 clocks its USB device from a divided output of the WiFi PLL, which the BSP's bsp/board/bl616dk/board.c sets up with GLB_Set_USB_CLK_From_WIFIPLL, and the radio's RF bring-up disturbs it.  ports/bl616/usb_cdc_bl616.c provides tdsh_bl616_console_restart(), which re-asserts the clock and re-initialises the device (re-registration is legal, USB-004), and ports/bl616/tang_ble.c calls it once the radio is up.  This is why the console's disappearance at radio start is neither a crash nor a reset, and leaves no record."
  sources:
    - "This project's ports/bl616/usb_cdc_bl616.c: tdsh_bl616_console_restart() and tdsh_bl616_console_init()"
    - "This project's ports/bl616/tang_ble.c: the call after the stack comes up, and the flash-crumb diagnostic that established it (removed in core-log entry 32)"
    - "core-log entries 27 to 30"
  verification: "Established on the board on 2026-10-11: the crumbs showed ble_start_ex completing every step while the heartbeat advanced, and the console re-enumerated as a new device after the restart, then survived a full blescan and two device pairings."

- record_id: USB-009
  kind: USB
  topic_id: USB
  title: "A relay-switched USB-C cable chooses one-wire or two-wire at a cold start"
  status: VERIFIED
  verified_date: 2026-10-29
  statement: "A USB-C to USB-C cable cut in half, with VBUS, GND, D+ and D- routed through a four-channel opto relay module and CC spliced permanently, was used to power and connect the board's OTG connector. The cable carries five conductors: thick red VBUS, thick grey GND, thin green D+, thin white D- and thin yellow CC; colour is not standardised in a C-to-C cable, so the reliable tells are that the two power conductors are thicker and that D+ and D- are twisted together as a pair while CC runs alone. With the board cold-started while all four contacts are made at once, the host enumerates SIPEED's FT2232 USB Debugger (0403:6010) with /dev/ttyUSB0 and /dev/ttyUSB1 and no CDC, which is one-wire. With GND and VBUS made first, the board left a few seconds to boot, and D+ and D- made after that, the host enumerates the TinyTang CDC (ffff:5454, SerialNumber 0.1.3) and the shell answers at the prompt, which is two-wire. Both devices arrive on the same host port, and a 0000-to-1111 cycle and a 0000-to-1001-to-1111 cycle each moved the port between the two in about 7 s, the old device disconnecting first. Both enumerations were at high speed, so the relay contacts and the splice carry 480 Mbps here."
  consequence: "The mode can be chosen at a cold start without moving either power cable, by keeping the data pair open while the board powers up and closing it afterwards; opening the VBUS contact is itself the power cycle that makes it a cold start. Two things follow for anyone repeating it: CC must never be switched, because a C-to-C link applies no VBUS at all until CC reports a sink, and relay contacts plus a splice on the data pair are electrically hostile even though they carried high speed on this bench. An A-to-C cable is not equivalent: it carries four insulated conductors and a bare shield drain, with the 56 kOhm CC pull-up inside the C plug rather than in the cable, so a splice that rejoins only the four conductors is complete."
  sources:
    - "Observed on this bench, 2026-10-29: journalctl -k USB traces on the host, lsusb and /dev/serial/by-id after each relay sequence"
    - "TinyNode's core-log entry 4 and its BRD-005 for the relay channels on D9..D12 and their digit order"
    - "BRD-006 for the two modes and what runs in each"
  verification: "Four transitions observed on 2026-10-29 on host port 1-2: 18:15:17 the CDC left and 18:15:51 the CDC enumerated; 18:17:39 the CDC left and 18:17:46 the FT2232 enumerated, both after relay sequences the user ran at the bench, and the user repeated both sequences successfully. The board's dedicated power input state was not separately recorded during these runs, so which input was supplying the board in each case rests on the bench setup rather than on a measurement."

- record_id: FLS-002
  kind: FLASH
  topic_id: FLS
  title: "Application at 0x40000 up to 0x1C0000 bytes, staged at 0x210000, and a soft reset lands in the vendor loader"
  status: VERIFIED
  verified_date: 2026-11-18
  statement: "Since 2026-11-18 (core-log entry 51) the application occupies flash from 0x40000 with a maximum of 0x1C0000 bytes (1,835,008), ending at the vendor's data record at 0x200000, and an image is staged at 0x210000, ending at 0x3D0000 below the crash recorder's sector at 0x3FF000; ports/bl616/tang_fw_update.c's static assertions hold those bounds and tools/tinytang_flash.py's FW_APP_MAX matches. The rest of this statement records the layout that replaced, unchanged in its other rules. The application occupied flash from 0x40000 with a maximum of 0xE0000 bytes (917,504), ending at 0x120000. A new image is staged in an erased region at 0x120000, which with the same maximum ends exactly at 0x200000, where the vendor's data record begins; it is verified against the file and only then copied into the application slot. The copy must run from .tcm_code with interrupts disabled, because once the first application sector is erased no instruction may be fetched from the application's XIP flash. The boot header carries magic at 0x00, 0x08 and 0x64, a CRC-32 of the first 252 bytes at 0xFC, and a body length at 0x84 counting bytes after the 4 KiB header region. A soft reset lands in the vendor loader. A read-back of the whole 4 MiB flash taken on 2026-09-26 holds data only at 0x0-0x1C000 (the vendor loader), 0x40000-0x76000 (the application then installed) and 0x200000-0x201000 (the vendor data record), and is erased everywhere else, so 0x76000-0x200000 held nothing to preserve. An earlier 0x80000 maximum, with staging at 0x100000, was Tang-Control's choice of layout (utils/firmware_image.h, whose own static assertions require only that the slot and the staging area fit below 0x200000), and the vendor loader does not enforce it: it booted images of 582,256 and 594,400 bytes, whose header body lengths exceed 0x80000."
  consequence: "tangflash validates the header and the file's length against it before erasing anything, and the user power-cycles afterwards; the vendor loader below 0x40000 is never touched. ports/bl616/tdsh_tang_flash.c sets FW_APP_MAX_SIZE 0xE0000 and FW_STAGING_BASE 0x120000, with static assertions that the slot stays below the staging area and the staging area below 0x200000, and tools/tinytang_flash.py's FW_APP_MAX matches. A board still running a build from before this change refuses an image over 0x80000 itself, so moving such a board across takes two installs: first an image under 0x80000 built with the new limits, then the large one. Bluetooth LE alone took the image past the old limit (BLE-002), and the new slot leaves about 323 KB of room above a 594,400-byte image."
  sources:
    - "Full flash read-back /home/vash/Desktop/tang-console138k-bl616-backup-20260926.bin (4,194,304 bytes), mapped in 4 KiB sectors on 2026-10-05"
    - "Tang-Control, utils/firmware_update.cpp: FW_APP_BASE, FW_STAGING_BASE, the sector helpers and the erase/write/verify loops"
    - "Tang-Control, utils/firmware_image.h: the flash-layout comment and the static assertions on the application and staging regions"
    - "This project's ports/bl616/tdsh_tang_flash.c: FW_APP_MAX_SIZE, FW_STAGING_BASE, FW_VENDOR_DATA, check_boot_header() and the static assertions"
  verification: "tangflash ran roughly a dozen times on 2026-10-03 under the old layout, each followed by a power cycle and a working console. On 2026-10-05 a non-Bluetooth image built with the new limits was installed by the old tangflash and booted, then the 582,256-byte Bluetooth image was installed by the new one and booted after a power cycle, and later 594,400-byte builds (the last cb9e7d4-dirty.aee808e) installed and booted the same way, each confirmed by platform. Revised 2026-10-11 (core-log entry 10): folded in the header layout, the staging procedure and the .tcm_code rule from the retired FLS-001, so this record stands alone. Revised 2026-11-18 (core-log entry 51): the slot was doubled because a Classic Bluetooth build is 1,074,784 bytes (BLE-020). The factory read-back above shows 0x201000-0x3FF000 erased, and the crash recorder already wrote 0x3FF000 through the same flash API. The board was moved across in two installs: bef2658-dirty.876b3f9 (803,632 bytes, built with the new layout) by the old tangflash, committing in 3 s, then bef2658-dirty.aa1a253 (1,074,784 bytes) staged at 0x210000 by the new one, committing in 5 s; the vendor loader booted it and platform confirmed each. The second is the first image over 0xE0000 this board has booted."

- record_id: FLS-003
  kind: FLASH
  topic_id: FLS
  title: "A watchdog reset lands in the vendor loader; crash records live at 0x3FF000"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "The BL616's watchdog (bflb_wdg, 32 kHz clock divided by 32, reset mode) resets the chip into the vendor loader, which, as after a software reset (FLS-002), starts SIPEED's FT2232 debugger instead of the application, so the board re-enumerates as /dev/ttyUSB0 and /dev/ttyUSB1 and needs a power cycle to run TinyTang again; the power cycle leaves RAM unusable, so a .noinit record does not survive. The reset recorder register GLB_RESET_STS0 reads 0x7D after a power-up; its bits are active low (wdt_rst_n is bit 3). The last 4 KB sector of the 4 MiB flash, 0x3FF000, lies in the region the full read-back of FLS-002 found erased, above the application slot, the staging area and the vendor data record at 0x200000."
  consequence: "ports/bl616/tang_crash.c writes its record and the last 32 (task, PC) samples to 0x3FF000 with interrupts off before resetting, and the next boot prints them, appends them to /sd/crash.log and erases the sector. tangflash calls tang_crash_suspend() before its commit, which runs with interrupts off for longer than the watchdog's 4 s."
  sources:
    - "Bouffalo SDK 7f44f9e: drivers/lhal/include/bflb_wdg.h, examples/peripherals/wdg/wdg_reset; drivers/soc/bl616/std/src/bl616_glb.c GLB_Get_Reset_Reason()"
    - "FLS-002's full flash read-back of 2026-09-26"
  verification: "On 2026-10-05 crash test trap, crash test spin and crash test hang each reset the board to the FT2232; after a power cycle the trap and spin records were read back from flash with the right task and PC, and the hang, which runs no code before the reset, left none, as designed. A later tangflash run with the recorder installed committed and booted (core-log entry 34)."

- record_id: FLS-004
  kind: FLASH
  topic_id: FLS
  title: "The BL616's loader is a Sipeed build, and where the full backups are"
  status: VERIFIED
  verified_date: 2026-10-06
  statement: "TangCore 0.9's installation writes bl616_fpga_partner_console138k.bin (88,672 bytes, MD5 4dbe9bb117d2dd186553340ab6ade45c) to the BL616 at 0x0 and its firmware at 0x40000. The board's own loader at 0x0, from the full BL616 read-back of 2026-09-26 (FLS-002), is not that file: 60,741 of its first 88,672 bytes differ, from 0x84 onwards, and the file's body after 0x1000 is found nowhere in the backup. It is therefore another build of Sipeed's FPGA-partner loader, most likely the one fitted at the factory. Copies of both full flashes are kept outside every repository in /run/media/vash/GIT/Tang-Console-138K-backups: tang-console138k-bl616-backup-20260926.bin (4,194,304 bytes, SHA-256 d0bce6135adf15cf9493a7c3f5d4b2310b33746f08151da2876019730d85e217) and tang-console138k-fpga-flash-backup-20261006.bin (16,777,216 bytes, SHA-256 2e4688e65ae85766d71b44817854fd9bbaffc58f7fb8557f0d103db1f7b5baaa), with SHA256SUMS.txt."
  consequence: "The loader that picks one-wire or two-wire at power-up (BRD-006) and that every warm reset lands in (FLS-003) is Sipeed's, not part of TangCore's package as released. With both backups the board can be returned to its state before TinyTang: the BL616 through Dev Cube and the FPGA's flash through Gowin Programmer or openFPGALoader -f."
  sources:
    - "TangCore 0.9 release: firmware-bl616/bl616_fpga_partner_console138k.bin and flash_console138k.ini"
    - "/home/vash/Desktop/tang-console138k-bl616-backup-20260926.bin and its copy on the GIT drive"
  verification: "Compared and copied on 2026-10-06; both copies were verified by SHA-256 against their sources (core-log entry 39)."

- record_id: PROT-001
  kind: PROTOCOL
  topic_id: PROT
  title: "Frame format between the BL616 and a loaded core"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "Frames in both directions are 0xAA, a 16-bit length high byte first, a length low byte, a type byte, then payload. The length counts the type byte, so a frame carrying n bytes of data has length n+1. A frame whose length high byte is 8 or more drops the receiver back to hunting for the next 0xAA."
  consequence: "ports/bl616/tang_fpga_link.h documents this and FPGA_FRAME_MAX is 2047; tang_fpga_frame() refuses longer frames rather than sending them. The reference firmware's fpga_tx_header() writes len >> 8 first, confirming the byte order."
  sources:
    - "nestang, src/iosys/iosys_bl616.v: the protocol comment block above the receiver, and the RECV_IDLE/RECV_LEN1/RECV_LEN2 state machine with its 'max frame length 2047' check"
    - "Tang-Control, utils/utils.cpp: fpga_tx_header() writing 0xAA, len >> 8, len & 0xFF, cmd"
  verification: "Implemented and working: the core-ID probe, the cartridge stream and the OSD writes all use it."

- record_id: PROT-002
  kind: PROTOCOL
  topic_id: PROT
  title: "The command set a loaded core understands"
  status: VERIFIED
  verified_date: 2026-11-21
  statement: "Commands to the core: 0x01 get core ID, 0x02 get core config string, 0x03 set core config, 0x04 move the OSD cursor to x,y, 0x05 display a string from the cursor, 0x06 set loading state, 0x07 load data to the ROM path, 0x08 overlay on/off, 0x09 send USB joystick state, 0x0a send a floppy sector, 0x0b write a disk management register, 0x0c send a PS/2 scancode, 0x0d debug printf. Responses from the core: 0x01 core ID, 0x02 config string, 0x03 joypad state every 20 ms, 0x04 a floppy sector write, 0x05 a floppy sector read."
  consequence: "ports/bl616 covers 0x01, 0x04, 0x05, 0x06, 0x07 and 0x08, which is what the core-ID probe, the cartridge loader and the OSD need, and since core-log entry 66 0x09, which carries the Classic Bluetooth pads to the game: hid1 and hid2 are big-endian words in tang_pad.h's SNES order with home in bit 12, which iosys_bl616.v's 12-bit SNES pads ignore (BLE-023). Not implemented: the floppy and PS/2 paths, which belong to other cores."
  sources:
    - "nestang, src/iosys/iosys_bl616.v: the command list in the header comment and the case statements in RECV_PARAM"
    - "`ports/bl616/tang_fpga_link.h` (FPGA_CMD_JOYSTICK); TinySNES `fpga/snes/src/iosys/iosys_bl616.v` and `snestang_top.v` (hid1 and hid2 into the SNES pads); TinyNES `fpga/ae350_soc/desk_link.sv` (0x09 into its PADS register)"
  verification: "Six of these commands are exercised on hardware: the core answers 0x01, casts a 131,088-byte ROM through 0x07, and draws through 0x04, 0x05 and 0x08. Revised 2026-11-21 (core-log entry 66): 0x09 is sent by the firmware and received by TinyNES, where the operator played with the 8BitDo over it; TinySNES's handling of it was read from its source and not run."

- record_id: PROT-003
  kind: PROTOCOL
  topic_id: PROT
  title: "The core link is UART1 at 2 Mbaud"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The BL616 reaches a loaded core on UART1, transmit GPIO 28 and receive GPIO 27, at 2,000,000 baud, 8N1. The core side is iosys_bl616's async receiver and transmitter, both parameterised with BAUD_RATE 2_000_000."
  consequence: "ports/bl616/tang_fpga_uart.c configures exactly this RP2350-free arrangement: GPIO 28 as UART1_TX, GPIO 27 as UART1_RX, and the RX side drained from an interrupt because the BL616's 32-byte FIFO cannot hold a burst at this rate."
  sources:
    - "Tang-Control, utils/init.cpp: bflb_gpio_uart_init for GPIO_PIN_28 as UART1_TX and GPIO_PIN_27 as UART1_RX in the non-Primer, non-Nano branch"
    - "nestang, src/iosys/iosys_bl616.v: 'localparam BAUD_RATE = 2_000_000' and the async_receiver/async_transmitter instantiations"
  verification: "fpga reports 'core 1 answering on UART1 at 2000000 baud'; a 131,088-byte ROM streams without a dropped byte."

- record_id: PROT-004
  kind: PROTOCOL
  topic_id: PROT
  title: "The core's on-screen text page: 32 by 28 cells of 8x8"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "A loaded core carries a text layer of 32 columns by 28 rows of 8x8 cells, drawn from a full ASCII bitmap font declared as FONT[0:127][0:7]. Each glyph is eight bytes, one per row, with the low bit the leftmost column; the eighth row is blank for most glyphs. Column 0 of every row draws in the cursor colour rather than the text colour, and cannot be switched off. The core draws its own logo into the same layer at LOGO_X 92 and LOGO_Y 201, 72 by 14 pixels, and it survives a clear because clearing writes the character buffer while the logo comes from a separate table."
  consequence: "ports/bl616/tang_osd.c clips text at the row end and its menu uses column 0 for the selection marker, which is the only highlight the page offers. The logo occupies rows 25 and 26 across columns 11 to 20, so anything scrolling on the page must stop at 25 rows; the console mirror that did so, tang_osd_term.c, was retired in 318b23c when the desktop layer replaced it, and the menu core has no page at all."
  sources:
    - "nestang, src/iosys/textdisp.v: the module comment '32x28 text display in 8x8 font', the LOGO_X/LOGO_Y constants, and the is_cursor and logo comparisons in the pixel logic"
    - "nestang, src/assets/font.vh: 'localparam [7:0] FONT[0:127][0:7]'"
    - "nestang, src/iosys/iosys_bl616.v: the comment on command 0x05, 'display string from cursor', and the cursor_x < 32 test"
  verification: "The user confirmed the page, the menu marker and the blinking cursor on hardware. The glyph table was decoded and checked: 'A', '0', '/', '_' and '.' render as expected. Revised 2026-10-11 (core-log entry 10): the consequence cited ports/bl616/tang_osd_term.c, removed on 2026-10-04."

- record_id: PROT-005
  kind: PROTOCOL
  topic_id: PROT
  title: "The overlay is a whole-picture layer, and a core starts with it on"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The overlay is not a per-pixel text mask: the HDMI mixer selects it wholesale with 'if (overlay) rgb <= overlay_color'. A core comes out of reset with the overlay asserted, since iosys_bl616 declares 'reg overlay_reg = 1'."
  consequence: "A cartridge loaded without clearing the overlay plays its music behind a black screen carrying only the core's logo, which reads as a video fault and is not one. This cost a session to find, with the game audible the whole time. ports/bl616/tang_fpga_uart.c sends command 0x08 with 0 before releasing the core, through tang_osd_set() so the module's idea of the state stays true."
  sources:
    - "nestang, src/hdmi2/nes2hdmi.sv line 210: 'if (overlay) rgb <= {overlay_color...}'"
    - "nestang, src/iosys/iosys_bl616.v: 'reg overlay_reg = 1; assign overlay = overlay_reg;' and the command 0x08 handling"
  verification: "Observed: the game ran with music and no picture until the overlay was cleared, then the intro screen appeared. Confirmed by the user."

- record_id: PROT-006
  kind: PROTOCOL
  topic_id: PROT
  title: "The core reports its joypad state unprompted every 20 ms"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "iosys_bl616 sends response 0x03 unprompted, with a frame length of 5, whenever the joypad state changes and at most every 20 ms: joy1 high byte, joy1 low byte, joy2 high byte, joy2 low byte. It does this whether or not the BL616 asked for anything. Tang-Control's menu is navigated by literal bit tests on that word - joy1 & 0x10 is up, 0x20 is down, 0x100 or 0x1 is choose - and its selection marker is a '>' written to column 0 of the active row."
  consequence: "A controller-driven menu needs no core change and no encoder: read the frame and redraw the marker. This project currently parses response 0x03 only to keep the reader in sync and discards it, so the capability is available and unbuilt. osd menu <n> is the seam it would drive."
  sources:
    - "nestang, src/iosys/iosys_bl616.v: the SEND_IDLE branch selecting SEND_JOYPAD on change with JOY_UPDATE_INTERVAL, and resp_frame_len <= 5"
    - "Tang-Control, ui/menu_manager.cpp: the joy1 bit tests and the column-0 marker writes"
  verification: "Read from both sources. The frames demonstrably arrive: the transport's frame parser has to skip them to stay synchronised."

- record_id: PROT-007
  kind: PROTOCOL
  topic_id: PROT
  title: "Streaming a ROM into a core that is not listening fails silently"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The ROM stream is one-way: the BL616 sends command 0x07 frames and the core consumes them, so with no core running - or with one running but its overlay still up - that second of UART traffic is discarded and nothing reports an error on either side. Nothing fails and nothing times out, and the visible result is a black screen that cannot be told from a video fault. The fpga probe between the two loads is what makes it detectable: it asks the core for its ID with command 0x01, proving something is answering before the ROM is committed. scripts/boot-cart.tdsh ran that check between its loads and exited non-zero when it failed, until it was retired with the nestang core in core-log entry 25; nesload remains."
  consequence: "The probe is not decoration but the only error detection in the cartridge path, so any reimplementation of the load sequence should keep a check between programming the core and streaming the ROM. Without it the failure surfaces later as an unexplained black screen."
  sources:
    - "This project's scripts/boot-cart.tdsh: the sequence and the check between the two loads"
    - "PROT-002: command 0x07 for ROM data and 0x01 for the core ID"
  verification: "Exercised on this board. scripts/boot-cart.tdsh has been run on its happy path and on its guard path (TDSH-004), and the black-screen-with-audio symptom was seen before the overlay clearing of PROT-005."

- record_id: PROT-008
  kind: PROTOCOL
  topic_id: PROT
  title: "Between a core loading and the desktop painting, the screen is the core's uninitialised text page"
  status: VERIFIED
  verified_date: 2026-10-04
  statement: "nes2hdmi's mixer takes the desktop layer only while the wide layer is enabled *and* the overlay is asserted; with the overlay on and the layer still off it falls to the overlay colour, which iosys draws from the legacy 32x28 text page (its textdisp instance). A core comes out of reset with the overlay already on (iosys_bl616.v: `reg overlay_reg = 1`, which is PROT-005), and that page's store, src/iosys/gowin_dpb_menu.v, carries no `initial` and no `readmem` at all, so the compositor is showing its power-on contents. The font is initialised -- textdisp.v says so in as many words -- which is why those contents render as recognisable glyphs rather than as noise."
  consequence: "Every tangload therefore shows the loaded core's own uninitialised page until something takes the screen. boot.tdsh issues, as boot-cart.tdsh did until core-log entry 25, `osd clear` after the fpga probe and before osd desk on; tang_osd_clear() blanks all 28 rows of 32 columns with spaces and asserts the overlay itself, so the window is blank rather than garbled. The window is longest on a core that never writes that page -- the menu core, which has no ROM menu -- and short-lived on nestang, where the firmware writes the menu into it."
  sources:
    - "src/nes2hdmi.sv: the rgb mixer's wide/overlay/picture priority"
    - "src/iosys/iosys_bl616.v: `reg overlay_reg = 1` and the textdisp instance driving overlay_color"
    - "src/iosys/gowin_dpb_menu.v: no initial block or $readmem"
    - "ports/bl616/tang_osd.c: tang_osd_clear()"
  verification: "Seen on this board on 2026-10-04 as stray characters between tangload and the desktop on the menu core, reported by the user and traced to the code above; cleared by adding osd clear, and the user confirmed the window is now blank."

- record_id: PROT-009
  kind: PROTOCOL
  topic_id: PROT
  title: "A pipelined layer must address the raster ahead by its own depth, or the previous line's blanking reaches the left edge"
  status: VERIFIED
  verified_date: 2026-10-04
  statement: "hdmi.sv's counters are documented as 'the pixel to be generated by the user in THIS clock and sent out in the NEXT clock': rgb is registered once in nes2hdmi.sv and video_data_period is registered once in hdmi.sv from the same cx/cy, so a one-register colour path is aligned. The counters are free-running over the whole frame -- at VIC 4, frame_width 1650 and frame_height 750 against a 1280x720 screen -- so the coordinate a deeper path was addressed with is, at the start of each line, a coordinate in the previous line's horizontal blanking. textdisp_wide as first carried was three registers deeper than the stock path and addressed its store with the live cx; its off-screen reads fall back to cell 0, so visible pixels 0-2 of every line were cell (0,0)'s glyph columns 7, 0 and 0 in that cell's colours."
  consequence: "The symptom is a column of 2-pixel dashes down the whole left edge whose colour and pattern follow whatever character is in the top-left cell -- green under the prompt's 'r', white under 'boot:' -- and which disappears when that cell is a space. patches/0007 addresses textdisp_wide four pixels ahead (its depth with the address now registered), wrapping into the next line and frame with frame_width/frame_height taken from hdmi, so color is the pixel for the coordinate being presented. Any future layer or stage added to this path must be counted in its look-ahead. tools/tb_textdisp_wide.sv streams a free-running 1650x750 raster and checks every visible pixel; a testbench that holds cx still between checks cannot see latency at all, which is how the first version passed."
  sources:
    - "nestang c2450818, src/hdmi2/hdmi.sv: the cx/cy counter comment, video_data_period <= cx < screen_width && cy < screen_height, frame_width 1650 for VIDEO_ID_CODE 4"
    - "nestang c2450818, src/nes2hdmi.sv: the single rgb register in the 'calc rgb value to hdmi' block"
    - "third_party/patches/0002-desktop-text-layer.patch, in git history since core-log entry 25: the original three-stage textdisp_wide addressed by cx"
    - "third_party/patches/0007-wide-layer-alignment.patch, in git history since core-log entry 25: the look-ahead and registered address"
  verification: "Seen on this board on 2026-10-04: dashes at the left edge in the top-left cell's colour, green with 'r' at cell (0,0), absent once help scrolled a line starting with a space into row 0, and white after a reboot with 'b' of 'boot:' there, matching that glyph's column-0 rows 0 and 6 in a photograph. The streamed testbench failed 445264 of 922881 visible pixels on the old module and passes all of them on the fixed one, and fails again with the look-ahead off by one. With 0007 deployed the user reports the left edge clean with 'r' at cell (0,0) and again after a reboot."

- record_id: PROT-010
  kind: PROTOCOL
  topic_id: PROT
  title: "The TinyNES AE350 boot ROM's load protocol, and the file a program can ask for"
  status: VERIFIED
  verified_date: 2026-10-13
  statement: "A TinyNES ae350_soc core (TinyNES firmware/include/tinynes.h and firmware/boot/load.c) does not speak the 0xAA frames: its A25 boot ROM prints TinyNES LOAD about once a second on UART1 at 2,000,000 baud and hunts for the magic TNL1 (0x314c4e54). The header is that magic, the load address, the length, the entry, the image's CRC-32 and the header's CRC-32 over the first 20 bytes, all little-endian, CRC-32 being zlib's. The image follows in 8 KiB blocks (the last shorter), each followed by its CRC-32. The ROM answers the header and each block with ACK 0x06, or NAK 0x15 and a letter (T timeout, H header CRC, A address, C block CRC, O overrun, I image CRC); a NAKed block is sent again, a NAKed header or image ends the load. After the last block it reads the image back from the SDRAM (0x40000000 to 0x41ffffff), answers once more, prints TinyNES RUN <entry> and jumps. A program built on TinyNES's runtime ends with TinyNES EXIT <code> and the ROM waits again. A program that wants a file prints TinyNES WANT <address> <bytes> and takes one more image the same way at that address, entry equal to the address, holding TNR1 (0x31524e54), the file's length and the file. A program that prints TinyNES LINK has turned the core's UART to link mode (TinyNES fpga/ae350_soc/desk_link.sv): from then on the core speaks the 0xAA frames, answers the core ID 0x01 with 0x4e, takes the overlay 0x08 and the desk layer's 0x13, 0x14 and 0x15, sends the joypad report 0x03 from its first Wii Classic Controller (D-pad in bits 4 to 7, the Classic's B as 0x100, its Y as 0x001, LB 0x400 for 260 ms after a tap of HOME) and sends the program's text as frames of type 0x20, a line or at most 128 bytes each; the ROM returns the UART to raw bytes when it restarts."
  consequence: "ports/bl616/ae350_load.c implements the sender and an ELF loader (PT_LOAD segments by physical address, gaps zero-filled, as TinyNES's tools/load_ae350.py), tested on the host by tools/tests/test_ae350_load.sh against a model of the receiver; ae350run in ports/bl616/tang_fpga_uart.c holds the UART lock, keeps the desk layer's readers off the receive ring, waits for TinyNES LOAD, sends the ELF and, on a WANT line, the file, prints the program's lines and returns its exit code at TinyNES EXIT, giving up after 300 s of silence. On TinyNES LINK it calls ae350_follow_link: it releases the lock and the pipe flag, so the desk task draws and reads the joypad report again, clears the overlay so the game is shown, re-arms the layer with tang_osd_desk_core_reloaded, then follows FPGA_RESP_AE350_TEXT (0x20) frames with tang_fpga_wait until TinyNES EXIT or a BAD line, and restores the overlay as it was before LINK. The tangload core-ID request a TinyNES core receives is ignored by the ROM's magic hunt. Lead, not finding: tang_fpga_core_id drains the receive ring, so a core-ID probe during a linked game (the OLED link's, or the fpga command) can lose a text frame, and a lost TinyNES EXIT leaves ae350run waiting out its 300 s."
  sources:
    - "TinyNES 710d52e: firmware/include/tinynes.h (TN_LOAD_*), firmware/boot/load.c, tools/load_ae350.py"
    - "TinyNES core-log entry 21: fpga/ae350_soc/desk_link.sv, exts_uart.sv, firmware/apps/nes_bench/main.cpp (TinyNES LINK)"
    - "This project's ports/bl616/ae350_load.c, ae350_load.h, tang_fpga_uart.c (cmd_ae350run) and tools/tests/tb_ae350_load.c"
  verification: "On this board on 2026-10-13 (core-log entry 48): ae350run loaded TinyNES's 625,292-byte player from the card and the player asked for and received Castlevania (USA) (Rev 1) from /root/data/nes, CRC 12a6cb14, and ran to TinyNES EXIT 0; the user then double-clicked .nes files on the desktop, played and returned. The BL616's ELF loader built an image identical to load_ae350.py's from the same file (CRC 4ad53a69). Revised 2026-10-13 (core-log entry 49): link mode added; on this board the user double-clicked a .nes file, toggled TinyDesk over the running game with HOME and back, moved the pointer with the D-pad, and quit to the desktop."

- record_id: PROT-011
  kind: PROTOCOL
  topic_id: PROT
  title: "The Tang's client for the node link: ask, retry, and ignore everything else"
  status: VERIFIED
  verified_date: 2026-10-27
  statement: "ports/bl616/tang_lora.c carries the Tang's side of the node link: it encodes one application message (tang_proto.c, the same codec the node runs), sends it in frames addressed to the node's module (1), and waits for a reply whose sequence matches the one it sent. A request is tried ten times before it reports failure, 1.2 s apart and 4 s per attempt, reusing the same sequence number so a late answer to an earlier attempt still counts. The command is `node`, not `tang`: `tang` already prints the game ini settings in this firmware."
  consequence: "The wait must discard rather than accept: the node shares this radio with its own Reticulum traffic, so a complete frame from the node that is not a reply to this sequence -- an announce, or a body whose CRC fails -- is thrown away and the wait continues. An earlier version ended the wait on the first complete message and so failed whenever an announce landed mid-exchange; that, plus clearing the reassembly buffer before decoding it, were the two defects that made first-contact testing look like a dead radio. Retrying is the Tang's job because it is the initiator, and the node's answers are idempotent, so the retries cost airtime and nothing else."
  sources:
    - "This project's ports/bl616/tang_lora.c: tang_request(), wait_reply(), send_message() and cmd_tang()"
    - "This project's ports/bl616/tang_proto.{c,h}, the same codec as nano-node/src/tang_proto in TinyNode"
    - "TinyNode's core-reference FRM-009 and FRM-010, which record the protocol and the address demultiplexing from the node's side"
  verification: "Measured on the board on 2026-10-27 with the lora core loaded and the module on PMOD0 across pins 7-12: `node status`, `node env`, `node gps`, `node ping`, `node time`, `node help` and an unknown word all returned the node's own text, six of six without a timeout once the retries were in, with the node reporting 35 known paths on its Reticulum stack at the same time."

- record_id: PROT-012
  kind: PROTOCOL
  topic_id: PROT
  title: "ae350run's card file service: read, list, input, and since entry 86 a program's saves written and deleted"
  status: VERIFIED
  verified_date: 2026-11-29
  statement: "ports/bl616/tang_fpga_uart.c ae350_file_service() answers, while ae350run runs a program in 2-wire mode, request lines 'TinyVCMI FILE <op> <address> <room> ...' with a 16-byte header, 'TVF1', status, size and count as little-endian words, then the op's data, delivered to <address> through the boot ROM's block protocol: READ <offset> <length> <path> a file's range, STAT <path> its size and kind, LIST <index> <path> a directory's records (kind byte, 32-bit size, name length, name), and INPUT the desk's keyboard and mouse since the last INPUT, 16 bytes, with the count of desk polls that saw the devices in the size field. Paths are under /sd/root/media/vcmi/ and may not be absolute or name a parent. Since core-log entry 86, WRITE <offset> <length> <crc> <total> <total crc> <path> takes a file a chunk of at most AE350_WRITE_CHUNK (4096) bytes at a time, the chunk's bytes following its line at once: ae350_file_write() takes all of them off the RX ring (ae350_read_byte, 200 ms a byte at most) before anything is checked, so the link stays in step whatever is wrong, refuses a chunk whose CRC-32 differs (IO, -5) or that arrived short (IO), a path that is not '<name>/saves/<rest>' (INVAL, -22) and a chunk out of order (INVAL, the program to start the file again), and writes the rest to the file's '.part' through the battery saves' ae350_save_arm() and ae350_save_raw(); the last chunk runs ae350_save_finish(), which checks the whole file's length and CRC-32, reads it back from the card and only then replaces the old file, and the answer is OK only if that put a verified file in place (s_ae350_save_verified). UNLINK <path> deletes such a file (OK, NONE -2, or IO). The status codes are the negative errno values. A chunk is held in a 4 KiB static buffer, which the firmware's static RAM shows, 233,319 to 237,416 bytes."
  consequence: "A program can keep files on the card across a power cycle without TinyTang knowing their names, and cannot write anywhere else: TinyExult keeps Exult's saves at exult/saves/<game>/ through its runtime's card-backed /ram directories (TinyExult core-log entry 6). The card is touched only between chunks, when the program is waiting for the answer, so the BL616's card writes, which hold it long enough to lose arriving bytes, cannot lose a chunk's; the cost is a round trip per 4 KiB, about 60 KB/s with the runtime's 10 us byte pacing. A request line that arrives damaged is not answered (as for READ), so a WRITE's payload is then read as text and dropped and the program, getting no answer, sends the chunk again."
  sources:
    - "This project's ports/bl616/tang_fpga_uart.c: ae350_file_service(), ae350_file_write(), ae350_save_path_ok(), ae350_save_arm(), ae350_save_raw(), ae350_save_finish() (s_ae350_save_verified), AE350_WRITE_CHUNK"
    - "This project's tools/tests/tb_tang_fpga_uart.c: the file service's STAT, READ, LIST and INPUT cases, and entry 86's WRITE and UNLINK cases (one and two chunks, damaged, outside saves/, short, out of order, UNLINK in and out of saves/)"
    - "TinyExult firmware/rt/card.c (tv_card_write, tv_card_unlink), firmware/rt/ramfs.c (tv_ram_persist), firmware/apps/save_test and firmware/apps/exult; its core-log entry 6"
  verification: "Host: tools/tests/run_all.sh --quick 48 of 48 with the new cases, and with the chunk CRC check disabled test_tang_fpga_uart failed at the damaged chunk. Board, on firmware daf62b5-dirty.affbf59 (2026-11-29): TinyExult's save_test wrote 102,400 and 10 bytes in 1,667 ms, each 'read back and verified', read both back into a second directory equal byte for byte, and deleted both; Exult saved a 189,517-byte game, which after a relay power cycle was read back in and loaded by the operator. The READ, STAT, LIST and INPUT ops were written in TinyVCMI's sessions (its core-log entries 47 to 56) and are recorded here from the source and this bench."

- record_id: NEST-001
  kind: EXTERNAL
  topic_id: NEST
  title: "nestang's FPGA-side USB host is low-speed only, with its protocol in a ROM"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "The USB host in the FPGA fabric supports low-speed USB (1.5 Mbps) only. It expects D+, D-, VBUS and GND with two external 15K pull-downs, and a 12 MHz clock on usbclk. There is no full-speed or high-speed handling in the design. Its low-level signalling engine is not pure logic: usb_hid_host.v instantiates usb_hid_host_rom and fetches instructions from a 1072-byte program loaded by $readmemh."
  consequence: "No full-speed or high-speed device can be used on the board's USB-A ports, whatever firmware is written, and raising the host's speed class would mean rewriting that ROM program as well as re-checking the electrical layer. Instruments: see NEST-002 for what the host does with what it reads."
  sources:
    - "nestang, src/usb_hid_host.v: the module comment 'This should support keyboard, mouse and gamepad input out of the box, over low-speed USB (1.5Mbps). Just connect D+, D-, VBUS (5V) and GND, and two 15K resistors between D+ and GND, D- and GND. Then provide a 12Mhz clock through usbclk.'"
    - "nestang, src/usb_hid_host.v: 'usb_hid_host_rom ukprom(.clk(usbclk), .adr(pc), .data(inst))' and the S_OPCODE/branch/jmppc decode"
    - "nestang, src/pll/pll_12.v and its instantiation feeding usbclk"
  verification: "Read from the source. Consistent with the observed device type classification in the same file, which checks bInterfaceClass == 3 and bInterfaceSubClass == 1 for keyboard and mouse and calls anything else a gamepad."

- record_id: NEST-002
  kind: EXTERNAL
  topic_id: NEST
  title: "nestang wires only the gamepad output, so keyboard input is discarded"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "usb_hid_host.v parses full keyboard reports, producing key_modifiers and key1 through key4 when a device identifies as a boot keyboard. In nestang_top.sv only .game_snes is connected; the keyboard outputs are left unconnected, and a search of the top level and iosys_bl616 for those signals finds nothing. The device type goes only to the LED."
  consequence: "A keyboard plugged into a USB-A port enumerates and is read, and every keystroke is then dropped. No keyboard can reach this firmware through those ports regardless of its speed. Adding the ability would mean a protocol extension and a rebuilt core, which this project has deliberately avoided."
  sources:
    - "nestang, src/nestang_top.sv: the usb_hid_host instantiation with only .usbclk, .usbrst_n, .usb_dm, .usb_dp, .game_snes, .typ and .conerr connected"
    - "nestang, src/usb_hid_host.v: the typ == 1 keyboard report layout with key_modifiers and key1..key4"
  verification: "Read from the source: a search for key1, key2, key_modifiers and 'keyboard' across nestang_top.sv and iosys_bl616.v returns nothing."

- record_id: TCTL-001
  kind: EXTERNAL
  topic_id: TCTL
  title: "Tang-Control draws and navigates its OSD from the BL616"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Tang-Control's OSD is entirely the BL616's work. overlay_cursor(x, y) and overlay_printf() are protocol commands 0x04 and 0x05. Navigation is a bit test on the joypad state the FPGA relays. Its file chooser, menu manager and on-screen console all draw this way, and the console's line editor prints an underscore as its caret and reads keys from key_buf[4], filled by a HID parser."
  consequence: "The OSD contract is fully reproducible from this project, which is what ports/bl616/tang_osd.c and tang_osd_term.c do. Tang-Control's menu and the menu this project draws independently converged on the same column-0 marker idiom."
  sources:
    - "Tang-Control, ui/menu_manager.cpp: overlay_cursor(0, options[active]) then overlay_printf('>')"
    - "Tang-Control, ui/console.cpp: the command console, the '_ ' caret, and key_input() over key_buf"
    - "Tang-Control, main.cpp: the receiver parsing response 0x03 into joy1_state and joy2_state"
  verification: "Read from the source, and the equivalents in this project were then built and confirmed on hardware by the user. Tang-Control itself was not run."

- record_id: TCTL-002
  kind: EXTERNAL
  topic_id: TCTL
  title: "Tang-Control treats the OTG connector's role as a build-time choice"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Tang-Control's CMake offers TANG_USB_CDC_CONSOLE, described as 'Use the Console 138K DEBUG/OTG port as a CDC console', defaulting OFF and permitted only when the board is console138k. With it off, main.cpp calls usbh_initialize(), fatfs_usbh_driver_register() and usb_gamepad_init(); with it on, usb_cdc_console_init() instead. The accompanying comment reads: 'The Console 138K retail board has onboard SD and FPGA-side controller ports, so dedicate the BL616 OTG connector to a PC-facing debug link.'"
  consequence: "The reference firmware does not attempt runtime role detection, and its own comment characterises this connector as a PC-facing debug link. That is consistent with USB-003's finding and is the strongest prior evidence that the connector is device-only by design."
  sources:
    - "Tang-Control, CMakeLists.txt: the TANG_USB_CDC_CONSOLE option, its console138k-only guard, and the conditional CONFIG_CHERRYUSB_DEVICE settings"
    - "Tang-Control, main.cpp: the #ifdef TANG_USB_CDC_CONSOLE branch choosing between usb_cdc_console_init() and usbh_initialize()"
  verification: "Read from the source. Not exercised: this project never ran Tang-Control's host build."

- record_id: TCTL-003
  kind: EXTERNAL
  topic_id: TCTL
  title: "Tang-Control normalises the core link's baud before JTAG"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Before programming a core, Tang-Control checks the FPGA UART's baud and returns both ends to 2 Mbps if an extended session had negotiated faster, using fpga_debug_set_baud then fpga_uart_set_baud. It also comments that all boards other than the Console pair use a 26 MHz crystal and scale the rate accordingly."
  consequence: "Its JTAG path assumes the core link is at 2 Mbps when it starts, which is the rate this project leaves it at. The 26 MHz scaling does not apply here: this board is a Console."
  sources:
    - "Tang-Control, fpga/programmer.cpp: the baud normalisation at the top of fpga_program()"
    - "Tang-Control, utils/init.cpp: the TANG_CONSOLE60K/TANG_CONSOLE138K branch selecting 2000000, and the else branch scaling by 40/26"
  verification: "Read from the source only. This project's tang_jtag_glue.h keeps the same constant behaviour as stubs."

- record_id: TCTL-004
  kind: EXTERNAL
  topic_id: TCTL
  title: "Tang-Control is a fork of nand2mario's firmware, and its USB identity is 0xFFFF:0x6160"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Tang-Control is a fork of nand2mario's firmware-bl616, the stock TangCore firmware for this board. Its CDC command console and the transport protocols behind it - the extended debug channel, the stream protocol and no-BOOT firmware update - are additions on its feature/usb-cdc-file-transfer branch, not stock behaviour. It identifies itself to the host as USB vendor 0xFFFF, product 0x6160."
  consequence: "A host client keyed to 0xFFFF:0x6160 will not find TinyTang, which presents 0xFFFF:0x5454. Command names this project inherited, such as tangput and tangflash, come from that console and deliberately match it. The stock firmware it forks has neither the console nor the transports, so its capabilities are not a floor TinyTang was standing on."
  sources:
    - "Tang-Control, README.md: 'This repo is a fork of nand2mario's firmware-bl616' and the list of what the fork adds over stock"
    - "Tang-Control, scripts/tangctl.py: USB_VID = 0xFFFF, USB_PID = 0x6160"
  verification: "Read from the README and the client. Tang-Control was never run by this project; the record is a statement about that firmware, not about ours."

- record_id: TCTL-005
  kind: EXTERNAL
  topic_id: TCTL
  title: "The three wiring modes, and which connector carries the CDC"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Tang-Control names three wiring arrangements. One-wire user mode runs TangCore normally. One-wire diag mode gives JTAG to the FPGA and the UART straight to the FPGA, for core load and execute, reached through the FT2232 debug cable. Two-wire debug mode connects the power cable and the CDC cable together, giving CDC file management, JTAG programming through a Pico 2, and no-BOOT BL616 flashing. The CDC arrives on the board's bottom-left USB-C port. Its client prints this explanation when it finds an FT2232 instead of a CDC device."
  consequence: "This is the vocabulary behind every '1-wire' and '2-wire' remark in this project's history, including the several sessions where the console was missing because the host was on the wrong path. When ffff:5454 is absent and 0403:6010 is present, the host is on the debug path, which is the one-wire arrangement."
  sources:
    - "Tang-Control, README.md: the three mode diagrams and their captions"
    - "Tang-Control, scripts/tangctl.py: the find_port() hint naming the FT2232, one-wire mode, and the bottom-left USB-C port for the CDC"
  verification: "Read from the README and the client. The FT2232 half is independently confirmed by BRD-004, which observed that device on this workstation while the CDC was absent."

- record_id: TCTL-006
  kind: EXTERNAL
  topic_id: TCTL
  title: "The TangCore core inventory and where an image is looked for"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "TangCore's core table is: id 1 NES, directory nes, image nestang.bin; id 2 SNES, snes, snestang.bin; id 3 Game Boy Advance, gba, gbatang.bin; id 4 MegaDrive or Genesis, genesis, mdtang.bin; id 5 Sega Master System, sms, smstang.bin; id 6 IBM PC/XT, pc, pctang.bin; and id 0x50 Phosphor, music, phosphortang.bin. An image is looked for first at cores/<board>/<name> and then at cores/<name>, taking the first that exists and is non-empty."
  consequence: "This is the naming every core image on the card follows, and why /root/cores/console138k/ is the directory that matters here. It also explains the core IDs the UART reports: nestang answers 1."
  sources:
    - "Tang-Control, core/cores.cpp: init_core_list() and find_core_for_board()"
  verification: "Confirmed against this board's own card: ls /cores/console138k lists nestang.bin, snestang.bin, gbatang.bin, mdtang.bin, smstang.bin, pctang.bin and phosphortang.bin among others, matching the table's names. Revised 2026-10-13 (core-log entry 47): the card's folders moved under the shell's home, /root (cores, scripts, music, ae350, ble and demos, with ROMs in /root/data/nes), and the firmware's paths followed; the paths above are the new ones."

- record_id: TCTL-007
  kind: EXTERNAL
  topic_id: TCTL
  title: "The retired host client's command surface"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "tangctl.py offers ping, status, rxstats with an optional reset, caps, peek, poke, baud, stream, bench, put, get, ls, rm, mkdir and firmware, run over the CDC as line commands with raw byte phases for transfers. caps, peek, poke and baud need a Phosphor core. There is no rename: rename is get, put under the new name, then rm. The firmware command patches and installs a BL616 image and the client waits for the device to disappear and return."
  consequence: "This is the capability being retired, and the list to consult when deciding what TinyTang should grow next. Two of these already have equivalents here - put and the firmware install, as tangput and tangflash - and the rest do not: TinyTang has a shell rather than a command protocol, so a client of this shape cannot talk to it unchanged."
  sources:
    - "Tang-Control, README.md: the tangctl.py command table and the note that rename does not exist"
    - "Tang-Control, scripts/tangctl.py: the command implementations"
  verification: "Read from the README and the client. None of these commands were exercised on hardware by this project."

- record_id: TCTL-008
  kind: EXTERNAL
  topic_id: TCTL
  title: "The no-BOOT firmware update procedure, in full"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "A build intended for installation has its boot header rewritten before transfer: the body length is written little-endian at 0x84 as the file size less 0x1000, and a CRC-32 of the first 252 bytes is written little-endian at 0xFC. The patched image is then sent over CDC with the firmware command, and the board is power-cycled afterwards, because the BL616 resets into its vendor loader and TangCore only returns on power-on. The client verifies the transfer by reading back the application's SHA-256 and comparing it with the local build, and it requires the transfer to sustain at least a megabyte per second while doing so."
  consequence: "This is the same header layout this project validates in FLS-002, now with the procedure and the verification step that surround it. The power-cycle requirement matches this project's experience exactly. Note that tangflash here does not patch a header: it expects an image already carrying a valid one."
  sources:
    - "Tang-Control, README.md: the inline header-patching script and the two-case flashing section"
    - "Tang-Control, scripts/tangctl.py: FW_APP_MAX_SIZE, FW_BOOT_HEADER_SIZE, FW_HEADER_REGION, check_boot_image(), read_status(), CRC_VERIFY_MIN_BYTES_PER_SECOND"
  verification: "Read from the README and the client. The header layout it depends on is confirmed independently by FLS-002."

- record_id: TCTL-009
  kind: EXTERNAL
  topic_id: TCTL
  title: "The FPGA UART receive path's design, and the counters it kept"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Tang-Control reworked the FPGA UART receive path to interrupt-driven RX with a TX mutex, reporting that this fixed gamepad and OSD stutter. Its receive task maintains counters for bytes drained, complete joypad frames, hardware FIFO overflows, the most bytes found waiting when the task woke, bytes skipped while searching for 0xAA, frames dropped for an unrecognised type, and the longest interval between polls. Its client exposes them through an rxstats command and can reset them."
  consequence: "This project reached the same conclusion independently - tang_fpga_uart.c drains the RX ring from an interrupt because the 32-byte FIFO cannot hold a burst at 2 Mbaud - and the counter set is worth adopting: resync_bytes and fifo_overflows are the two that would have diagnosed the framing and rate problems faster than the logs did."
  sources:
    - "Tang-Control, utils/utils.h: struct fpga_rx_stats and fpga_rx_get_stats/fpga_rx_reset_stats"
    - "Tang-Control, README.md: 'FPGA UART RX rework - interrupt-driven RX + a TX mutex (fixes gamepad/OSD stutter)'"
  verification: "Read from the header and the README. This project's own ISR-drained ring is confirmed working by every UART operation it performs; the counters are not implemented here."

- record_id: TCTL-010
  kind: EXTERNAL
  topic_id: TCTL
  title: "The helper scripts that are being retired"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Alongside the client, Tang-Control carries liveuart.py and liveuart_draw.py to decode and visualise BL616 to FPGA UART traffic, print_uart.py for a raw dump, jtag.py with tdi_compare.py and crc16.sh as JTAG programming verification helpers, and fs.py to convert a Gowin .fs bitstream to the .bin this board loads."
  consequence: "liveuart is the most directly useful of these: it is a decoder for the exact protocol PROT-001 describes, and its visualiser would make the joypad and OSD traffic visible in a way neither project's text logs do. fs.py matters because this board consumes .bin, not .fs."
  sources:
    - "Tang-Control, README.md: the debug scripts section"
    - "Tang-Control, scripts/: the file listing"
  verification: "Read from the README and the directory listing. None of these scripts was run by this project."

- record_id: TCTL-011
  kind: EXTERNAL
  topic_id: TCTL
  title: "Tang-Control's standing: the architecture of record for Phosphor and later cores"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Stated by the user on 2026-10-03: Tang-Control is the architecture of record for the Phosphor core and for the cores that follow it, and it is hardware-verified as a whole because this project was built starting from it. The lineage is visible in this tree, where the board layer, the JTAG path, the SD gate, the UART1 contract and the flash layout all descend from Tang-Control."
  consequence: "This is why the TCTL records are worth carrying past retirement, and why a board-layer question should be taken to Tang-Control rather than to nand2mario's stock firmware. It does not make any individual claim verified: a record's own status still reports whether that specific fact was confirmed on this hardware or only read from a source."
  sources:
    - "Project statement recorded with the user, 2026-10-03"
  verification: "The lineage is visible in this tree and the inherited board layer has been exercised here. Tang-Control's hardware verification as a whole is the user's assertion and is not something this project's own runs can establish."

- record_id: TDSH-002
  kind: EXTERNAL
  topic_id: TDSH
  title: "The shell's terminal output is a small, closed set of sequences"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The line editor and builtins emit: carriage return, line feed, ESC [ 2 K to erase a line, ESC [ 2 J and ESC [ H to clear and home, ESC [ <n> C and ESC [ <n> D to move the cursor, and SGR colour sequences. The editor redraws a line by emitting CR, erase-line, then the prompt and buffer, then a cursor-left by the number of characters past the cursor. Nothing else is emitted."
  consequence: "Anything that renders the console needs to understand only that set. A renderer on a narrow page must treat CR as the start of the logical line rather than the row, because on a 32-column page a row-based CR leaves the tail of the previous render behind on every keystroke of a wrapped line. The renderer built on this, tang_osd_term.c, was retired in 318b23c; the desktop's Terminal window now draws the shell."
  sources:
    - "third_party/tinydesk-shell/src/core/tdsh_terminal.c: redraw(), and the ESC [ C / ESC [ D writes in the arrow-key handling"
    - "third_party/tinydesk-shell/src/core/tdsh_builtin.c: the clear builtin's ESC [ H ESC [ 2 J"
  verification: "A console mirror was built against this set and the user confirmed the result on the core's screen. Revised 2026-10-11 (core-log entry 10): the consequence cited ports/bl616/tang_osd_term.c, removed on 2026-10-04."

- record_id: TDSH-004
  kind: EXTERNAL
  topic_id: TDSH
  title: "TinyDesk Shell v0.1.5: its script language, terminal interface and board numbers"
  status: VERIFIED
  verified_date: 2026-10-06
  statement: "The shell is TinyDesk Shell v0.1.6 at commit e85ad85b11aac2bf0f609ad346b0e242d4ce4a7d, from github.com/tinydesk-project/tinydesk-shell, consumed as the third_party/tinydesk-shell submodule; its portable core is C11 and MIT licensed, and it also ships POSIX and Windows host ports. The script language, uScript 1.1.1, provides variables, quoting, command substitution, arithmetic, if/elseif/else/endif, while/endwhile, for/endfor, functions with return statuses, pipes up to eight stages, and redirection; tdsh run passes no arguments to a script, and a script inherits the caller's variables. The line editor redraws command lines that wrap over several rows. tdsh_terminal_io_t has two optional members: columns(), the terminal's width read once per line, and read_byte_timeout(), with which the editor may ask the terminal for its width (ESC[6n); with neither, the editor assumes 80 columns. tdsh_board_int() in src/core/tdsh_board.c reads board configuration numbers as decimal or 0x hexadecimal, never octal (08 is 8 and 010 is 10). The ESP-IDF port makes network mode and network autowifi root-only. The release carries STANDARDS.md (TDSH-005)."
  consequence: "scripts/boot-cart.tdsh, retired in core-log entry 25, was written in this language and needed nothing beyond if, $?, and two variables; this port's commands are registered through tdsh_register_commands(). This port fills columns() from the width TinyDesk's Terminal window reports, through tdsh_bl616_terminal_set_columns() from the bridge's start() and resize(), and returns 0 at the console so the editor keeps 80. It offers no read_byte_timeout(), because at the console both the layer and a host terminal would answer the width query. Without columns() the editor wrapped the 76-column window at 80, putting four characters on the row after every full one. The port uses neither board configuration nor the network commands, so v0.1.5 needed no change here."
  sources:
    - "tinydesk-project/tinydesk-shell v0.1.6 (e85ad85): CHANGELOG.md, include/tdsh.h, include/tdsh_terminal.h (tdsh_terminal_io_t), src/core/tdsh_terminal.c (terminal_columns()), src/core/tdsh_board.c"
    - "third_party/tinydesk-shell/docs/SCRIPTING.md: the language reference, the run forms, and the limits table"
  verification: "Built into this firmware and running since v0.1.3 (2026-10-03); boot-cart.tdsh has been run on its happy and guard paths. Under v0.1.4 on 2026-10-05 the user confirmed that long lines wrap correctly in the console and the Terminal window once columns() was filled, and that Tab completion works. v0.1.5 was diffed against v0.1.4 and built into this firmware on 2026-10-06; upstream ctest 8/8 passed in a clean clone; the user confirmed the console, the desktop, the Terminal, Files, F12, Castlevania and Phosphor (core-log entry 37). Revised 2026-10-11 (core-log entry 10): folded in the language from the retired TDSH-001 and the terminal interface from the retired TDSH-003. Revised 2026-10-21 (core-log entry 8): the pin moved to v0.1.6 (e85ad85) because a script launched from the desktop failed with no output; v0.1.6's load_script() prints 'uscript: <file>:<line>: not enough memory to load the script' (upstream #2), which this board then reproduced, and it also adds peek and poke on the ESP32 ports, overlapping memory regions, and a macOS build fix. The portable core this board uses is otherwise unchanged, and scripts/apply-tdsh-patches.sh reports the limits patch as already upstream."

- record_id: TDSH-005
  kind: EXTERNAL
  topic_id: TDSH
  title: "Upstream's standards for ports"
  status: SOURCED
  verified_date: 2026-10-06
  statement: "STANDARDS.md, added in TinyDesk Shell v0.1.5 for both projects, sets rules that apply to community ports. A port is described as 'Name, a port of TinyDesk Shell to platform' (TinyTang is the given example) and must not start its name with TinyDesk. It picks one 2-8 letter prefix for every name it owns -- C symbols, macros, port-only files, build switches, board keys -- recorded in the Community ports table of the TinyDesk Shell README, which lists TinyTang with the prefix 'not chosen yet' while the standard's own examples use tang. Files implementing an upstream interface are named tdsh_platform_<platform>.c, tdsh_fs_<platform>.c, td_hal_<platform>.c and tdsh_bridge_<platform>.c; a port defines no new td_ or tdsh_ symbols except entry points named tdsh_<platform>_<verb>. Upstream code is tracked as submodules at a release tag and never edited in place: a needed change is a patch in third_party/patches/ applied by an idempotent script, listed in THIRD_PARTY.md and matched by an upstream issue or pull request, and both repositories' host tests must pass at the pinned commit. Commands are lowercase without separators, one per subject with verbs as subcommands; upstream's command names and gpio, spi, i2c, uart, adc, pwm, usb, sd, eth, wifi and ota are reserved; a generic port command should carry the prefix. Scripts end in .tdsh and start with #!/bin/tdsh. The platform string is <platform>/<threading>, then ', <port name> <version or build id>'. Commit subjects read 'Area: what changed' without a full stop, and a pull request states what changed for users, the platforms it was built and run on, and that host tests pass without warnings. A system-wide boot script, displays drawn outside the terminal, and audio and media playback commands are listed as not standardised, with ports asked to open issues describing what they did. Limits in tdsh.h are listed as a known deviation because they are not wrapped in #ifndef."
  consequence: "This port already matches the platform string, the script header, the submodule rules and the tang prefix in practice. It does not yet match the file naming (td_bridge_bl616.c should be tdsh_bridge_bl616.c; fpga_frames.c, usb_cdc_bl616.c, tdsh_tang_flash.c, td_desktop_bl616.c and td_phosphor_app.cpp lack the prefix) or the command naming (blescan, blekbd and blemouse would be ble subcommands; crash and the usb* commands are generic); the standard asks for these when the files are next worked on. Declaring the tang prefix upstream, and an issue or pull request making TDSH_SCRIPT_TASK_STACK overridable (the 32 KB request behind BL6-009), are the obvious first contributions."
  sources:
    - "tinydesk-project/tinydesk-shell v0.1.5 (8456dd1): STANDARDS.md, README.md Community ports, CONTRIBUTING.md"
  verification: "Read on 2026-10-06; this port's script headers and platform string were checked against it, and the deviations listed come from its file and command names. Not yet discussed with the author."

- record_id: TDSH-008
  kind: EXTERNAL
  topic_id: TDSH
  title: "Script session limits: why desktop scripts failed, and the 48-variable session that fits"
  status: VERIFIED
  verified_date: 2026-10-06
  statement: "tdsh run starts each script with a tdsh_script_job_t holding a full copy of the session, then a worker task with TDSH_SCRIPT_TASK_STACK of stack, then the script's runtime. Upstream v0.1.5 fixes TDSH_MAX_VARS 64, TDSH_VAR_NAME_MAX 32, TDSH_VAR_VALUE_MAX 256 and TDSH_SCRIPT_TASK_STACK 32768, giving a 19,096 B session on a 32-bit target (18,496 B of it the variable table) and a 19,352 B job, none overridable by a build. With those, on this board with Bluetooth and two devices connected and the desktop open, the heap had 48,208 B free with a 40,536 B largest block and about 7.7 KB outside it, and scripts opened from the Files app returned with no output: a 1,056 B tdsh_realloc of the script's line table (src/core/tdsh_script.c:189) was refused. TinyTang's carried patch, third_party/patches/tdsh/0001-configurable-script-limits.patch, wraps the four limits in #ifndef, keeping the upstream defaults and keeping each script's own session and variable copy; the header requires the same definitions in every component that includes tdsh.h, because the variable limits change tdsh_session_t's layout, and buffers include their terminating NUL. TinyTang sets TDSH_MAX_VARS=48, TDSH_VAR_NAME_MAX=32, TDSH_VAR_VALUE_MAX=128 and TDSH_SCRIPT_TASK_STACK=16384: the 7728 B variable table gives an 8328 B target session and an 8584 B script job, saving 10768 B per session against upstream defaults (8344 B and 8600 B on a 64-bit host). The comprehensive upstream fixture exceeds 32 variables and passes at 48; the usable name and value lengths are 31 and 127 bytes."
  consequence: "The larger table is a port choice, not a standard limit or a guarantee for all future scripts. CMake applies the patch idempotently before compilation and sets the same definitions for the shell, desktop, bridge and all C/C++ port sources. A 32-variable configuration was tried first and dropped because the upstream fixture needs more. A later desktop launch while the Phosphor window was open failed at xTaskCreate's 16384 B stack allocation before tangload could stop playback; playback was not an intentional core-load interlock. The app reserved 24576 B for 256 names regardless of file count; allocating 96 B per actual eligible file, capped at 256, reduces the tested 19-file catalog to 1824 B and lets those launches fit. The active-worker readouts support a bounded 16384 B future metadata/artwork budget for this configuration, not a reservation or a qualified decoder; docs/phosphor-memory-budget.md states the scope. The findings are upstream issue tinydesk-project/tinydesk-shell #2, whose author approved guards, consistent overrides and unchanged variable copies; remove the carried patch when a pinned release supplies the guards. A separate upstream request for an error on script-loading allocation failure is pending."
  sources:
    - "third_party/tinydesk-shell @ 8456dd1 with third_party/patches/tdsh/0001-configurable-script-limits.patch: include/tdsh.h, README.md, src/core/tdsh_script.c, src/core/tdsh_core.c, tests/test_full_uscript.c and tests/scripts/test_full_uscript_1_1.tdsh"
    - "CMakeLists.txt, scripts/apply-tdsh-patches.sh, tools/tests/test_script_limits.sh and tb_script_limits.c; BL616 ELF s_session symbol"
    - "Bouffalo SDK components/os/freertos/tasks.c: xTaskCreate stack allocation, caller 0xa00416d6 in the failed builds"
    - "ports/bl616/phosphor/td_phosphor_app.cpp: launch, load_folder and on_close; tools/tests/test_phosphor_catalog.sh"
    - "tools/make_script_heap_probe.py and guarded two-wire ble/crash readouts on 2026-10-06"
    - "https://github.com/tinydesk-project/tinydesk-shell/issues/2"
  verification: "The upstream-default failure was measured on this board on 2026-10-06 and the session size confirmed at 19,112 B on a 64-bit host build (core-log entry 39). Firmware f3097e1-dirty.a912290 was flashed, confirmed by platform and accepted by the user after repeated desktop core swaps while music played with the Phosphor window open. No allocations were refused after those tests and no crash record was present. With both Bluetooth devices ready, the generated Castlevania launcher measured 24936 B free of 135536 B, largest block 19372 B, at all three checkpoints while its copied session, worker stack and interpreter were live; the user confirmed completion. These are sampled values, not an all-time minimum. Script stack use was 10728/16384 B. The catalog regression fails against the original scan and passes sizing, filtering, sorting, bounds, directory-change and error cleanup checks against the fix. Upstream host suites pass Shell 8/8 and TinyDesk 10/10 at defaults and at 48 variables/128-byte values; native suites keep the default 32 KB stack because Linux pthread runs with 16 KB crashed in the script tests, so the 16 KB request was checked separately and on hardware. Reconstruction of the carried patch matched the submodule byte for byte. Revised 2026-10-11 (core-log entry 10): folded in the failure from the retired TDSH-006 and the patch from the retired TDSH-007."

- record_id: TDESK-002
  kind: EXTERNAL
  topic_id: TDESK
  title: "Screen memory is columns times rows times eight bytes, doubled"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "td_config.h sizes every static pool. Each screen buffer costs TD_MAX_COLS x TD_MAX_ROWS x 8 bytes and there are two of them. The PC defaults are 400 by 150; the ESP-IDF builds set smaller limits, with one ESP32-C6 variant using 256x96 and another 80x25 with TD_VT_SCROLLBACK 12 and TD_MAX_WIDGETS 96. The smallest usable desktop is 40 by 12."
  consequence: "This port compiles the desktop at 80 by 45, matching the COLS and ROWS parameters of fpga/desktop/textdisp_wide.sv, so each screen buffer is 28,808 bytes and the pair is 57,616; the same grid costs a 14,400-byte desk shadow and two 18,364-byte virtual terminals. It sets TD_VT_SCROLLBACK 4 and TD_MAX_WIDGETS 64, because 12 scrollback rows were 3,840 bytes per terminal and the widget pool is 148 bytes a slot. The geometry must divide evenly and the terminal's reported size is clamped to it, and because the grid is a joint firmware and FPGA constant, changing it means rebuilding the desktop core."
  sources:
    - "third_party/tinydesk/include/tinydesk/td_config.h: the TD_MAX_COLS/TD_MAX_ROWS comment and the pool definitions"
    - "third_party/tinydesk/ports/esp32c6/components/tinydesk/CMakeLists.txt: the two TD_SCREEN_LIMITS settings"
    - "This project's CMakeLists.txt: -DTD_MAX_COLS=80 -DTD_MAX_ROWS=45 -DTD_VT_SCROLLBACK=4 -DTD_MAX_WIDGETS=64, and fpga/desktop/textdisp_wide.sv's parameter integer COLS = 80, ROWS = 45"
  verification: "The linker reports s_front and s_back at 28,808 bytes each, which is 80x45x8 plus the buffer's two int fields, with the three other grid users at 14,400 and 18,364 bytes. Revised 2026-10-27 (core-log entry 52): the geometry in force is 80 by 45 rather than the 100 by 30 this record described, the 24,008-byte figure was from that older geometry, and the scrollback and widget pool were reduced in the same cycle."

- record_id: TDESK-003
  kind: EXTERNAL
  topic_id: TDESK
  title: "TinyDesk's filesystem is written against stdio and deploys unmodified"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "TinyDesk's Files and Editor reach the disk through a td_fs_ops_t vtable supplied by ports/common/td_fs_stdio.c, which is implemented on top of stdio, dirent.h and sys/stat.h. The ESP-IDF port uses the same file through its VFS. Its root string is copied at construction, and all paths are formed below it."
  consequence: "This project already provides that API over FatFS as a newlib syscall layer, so td_fs_stdio.c compiles here unchanged - no filesystem port was written. This was the piece expected to be the bulk of the work and it turned out to be free."
  sources:
    - "third_party/tinydesk/ports/common/td_fs_stdio.c: the file comment 'td_fs_ops_t on top of the C library and <dirent.h>. Used by the desktop hosts and by the ESP-IDF port (its VFS provides the same calls for LittleFS).'"
    - "This project's ports/bl616/tdsh_fs_bl616.c: _open_r, _read_r, _write_r, _lseek_r, _stat_r, _fstat_r, _unlink_r, _mkdir_r, _rename_r, and opendir/readdir/closedir over FatFS"
  verification: "The user confirmed the file created from the shell with touch and echo appears in the desktop's Files window, and that editing and saving it in the Editor reaches the card."

- record_id: TDESK-004
  kind: EXTERNAL
  topic_id: TDESK
  title: "The Terminal app requires a td_term_backend_t and says so when it has none"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The Terminal app draws 'No shell backend in this build.' and a second line naming td_terminal_set_backend() exactly when its static s_backend pointer is NULL. With a backend installed it starts it on first draw, forwards keystrokes through backend->write, polls backend->read into its terminal emulator each tick, resizes the emulator to the window, and offers scrollback."
  consequence: "That message is a precise indicator, not a fault: it means the port has not installed a backend. ports/bl616/td_desktop_bl616.c installs one from td_bridge_bl616.c."
  sources:
    - "third_party/tinydesk/apps/terminal.c: on_draw()'s 'if (!s_backend)' branch, and the start/read/write calls in the tick and key paths"
    - "third_party/tinydesk/apps/td_apps.h: 'void td_terminal_set_backend(const td_term_backend_t *backend);'"
  verification: "Seen on hardware before the bridge existed, and gone after it was installed."

- record_id: TDESK-005
  kind: EXTERNAL
  topic_id: TDESK
  title: "A Terminal backend is start/read/write/user, and the reference runs the shell in a task"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "td_term_backend_t has name, start(ctx, cols, rows), read(ctx, buf, cap), write(ctx, buf, len), user(ctx) and set_user(ctx, user), with resize optional. The ESP32-C6 implementation starts a shell in its own FreeRTOS task whose stdin and stdout are a funopen stream over two stream buffers: keys go in through write, output comes back through read, and a break check pulls Ctrl+C out of the input buffer for long-running commands."
  consequence: "ports/bl616/td_bridge_bl616.c follows this shape with plain rings rather than stream buffers, since this build has no stream-buffer configuration, and adds a shutdown path the reference does not need: the inner shell must be ended when the desktop exits, or it would read the console alongside the outer one."
  sources:
    - "third_party/tinydesk/ports/esp32c6/main/tdsh_bridge_esp.c: the whole file, including the stream buffer sizes and the shell task"
    - "third_party/tinydesk/ports/common/tdsh_bridge.h: the host backend's interface"
  verification: "Built and running: tdsh run /scripts/boot-cart.tdsh typed into the Terminal window boots a core and starts a cartridge, and the shell's logging appears in the vterm."

- record_id: TDESK-006
  kind: EXTERNAL
  topic_id: TDESK
  title: "The Editor saves with Ctrl+S, which a board port cannot guarantee arrives"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The Editor's key handler saves on Ctrl+S, closes on Ctrl+W or Ctrl+Q or Esc, and offers Save|Discard|Cancel when closing with unsaved changes. On a host, the HAL puts the local terminal into raw mode and clears IXON before starting, with a comment noting that ISIG is cleared so Ctrl+C arrives as 0x03."
  consequence: "A board port cannot do that: there is no termios on the BL616, so software flow control on the user's terminal is untouched. With IXON on, Ctrl+S is swallowed as XOFF and stops the display, which reads exactly like a hang; Ctrl+Q restores it. The Editor's other save path through Ctrl+W avoids it. Ctrl+A is also screen's command prefix, so select-all does not arrive under screen."
  sources:
    - "third_party/tinydesk/apps/editor.c: the ctrl test and the 's' case, and the unsaved-changes message box"
    - "third_party/tinydesk/ports/posix/hal_posix.c: 'raw.c_iflag &= ~(BRKINT | ICRNL | INPCK | ISTRIP | IXON)' and 'raw.c_lflag &= ~(ECHO | ICANON | IEXTEN | ISIG); /* Ctrl+C arrives as 0x03 */'"
    - "third_party/tinydesk/src/input.c: the 0x01 to 0x1A mapping to a key with TD_MOD_CTRL"
  verification: "Observed on hardware: Ctrl+S appeared to freeze the desktop and saved nothing; Ctrl+W saved successfully. The IXON explanation is from the source, not from an instrumented measurement of the terminal."

- record_id: TDESK-007
  kind: EXTERNAL
  topic_id: TDESK
  title: "td_run() returns after td_quit(); System Monitor and Task Manager read sysinfo"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The documented sequence is td_init(&hal), td_run(), td_shutdown(), and td_run() returns after td_quit(); the System menu's last item calls td_quit(). td_shutdown() restores the terminal. System Monitor reads free_heap, min_free_heap, total_heap, task_count and cpu_mhz; Task Manager reads tasks(out, max) filling name, state, priority, core, stack_free and cpu_tenths, with -1 documented as 'unknown'."
  consequence: "The desktop can be launched from a shell command and the prompt returns when the user quits it, which is how ports/bl616/td_desktop_bl616.c's desktop command is built. Leaving those sysinfo members NULL is what left both apps drawing empty frames; both are now supplied."
  sources:
    - "third_party/tinydesk/include/tinydesk/td.h: 'td_run(); // returns after td_quit()'"
    - "third_party/tinydesk/include/tinydesk/td_sysinfo.h: the heap, task and cpu_mhz members and the td_task_info_t definition"
    - "third_party/tinydesk/src/wm.c: the td_quit() call on the System menu's last item"
  verification: "Quitting the desktop returns 'desktop: exited' and the shell prompt, confirmed by the user. The heap and task members were added after both apps were reported blank; their effect was not separately re-confirmed."

- record_id: TDESK-008
  kind: EXTERNAL
  topic_id: TDESK
  title: "Four apps cannot be built here: they need sockets and mbedTLS"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "Network, MQTT, Modbus and Software Update, together with their shared proto/ layer, are built on proto/td_sock.c and proto/td_tls.c: the first includes netdb.h, sys/socket.h, arpa/inet.h and esp_timer.h; the second includes mbedtls/net_sockets.h and esp_crt_bundle.h. Nothing resembling that stack exists on the BL616."
  consequence: "This project compiles a subset of apps and supplies its own td_apps_register_all(), which registers Terminal, Files, Editor, System Monitor, Task Manager, Log Viewer, Settings, Counter and About, plus the clock and the session. apps/apps.c, mqtt.c, modbus.c, network.c and update.c are left out of the build."
  sources:
    - "third_party/tinydesk/proto/td_sock.c and td_tls.c: the includes"
    - "third_party/tinydesk/apps/apps.c: td_apps_register_all() and td_proto_service_start()"
  verification: "The build fails without this exclusion and succeeds with it; the excluded apps have no entry point that would work here in any case."

- record_id: TDESK-009
  kind: EXTERNAL
  topic_id: TDESK
  title: "The desktop's app set, as named in the start menu"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "Each app registers a td_app_t of name and icon: About, Counter, Editor, Files, Log Viewer, Settings, System Monitor, Task Manager and Terminal. Date & time is not a start-menu app: it is opened by clicking the taskbar clock, and the desktop itself - taskbar, start menu, window management and desktop icons - is core. Desktop icons come from the current user's Desktop folder, and a right-click on a .tdsh file offers Run, which opens the Terminal and runs the script."
  consequence: "Nine menu entries plus the clock. For the root user the desktop folder resolves below the filesystem root, which here is /sd, so the shell reaches it as /root/Desktop."
  sources:
    - "third_party/tinydesk/apps/*.c: the s_app definitions and td_app_register() calls"
    - "third_party/tinydesk/apps/session.c: compute_paths(), giving root the home '<root>/root'"
    - "third_party/tinydesk-shell/docs/SCRIPTING.md: 'TinyDesk desktop: right-click, Run, opens the Terminal window and runs tdsh run'"
  verification: "The user worked through the desktop and found the filesystem, the Editor, the Terminal and window management working. The desktop-icon path was not separately exercised."

- record_id: TDESK-011
  kind: EXTERNAL
  topic_id: TDESK
  title: "TinyDesk's delete confirmations focus their Delete button"
  status: SOURCED
  verified_date: 2026-10-04
  statement: "files.c binds the Delete key to do_delete(), which opens td_msgbox(\"Confirm\", \"Delete <name>?\", \"Delete|Cancel\"), and the desktop's icon menu reaches the same dialog through ask_delete(). td_msgbox adds its buttons in the order given and a window's first focusable widget takes the focus (widgets.c: `if (focusable && !win->focus) win->focus = w`), so Delete is focused; a focused button activates on Enter or Space (widget_key), and delete_answer() removes the file for button 0 with no further step."
  consequence: "Delete followed by Enter or Space removes the selected file. On this board the keyboard's Delete arrives as ESC [ 3 ~ (tang_key.c), which the desktop reads as TD_KEY_DELETE. /root/scripts/boot.tdsh sorts first in its folder, and without it the board boots on the FPGA's own core (DEV-006); restoring it is a tangput of scripts/boot.tdsh. This is TinyDesk's design as written, recorded so it is not mistaken for a fault; the project is not raising it upstream. When boot.tdsh went missing on 2026-10-04 this dialog was first suspected, but the user had deleted the file themselves."
  sources:
    - "third_party/tinydesk @ 791cad8, apps/files.c: do_delete(), delete_answer(), the TD_KEY_DELETE case in the list's key handler"
    - "third_party/tinydesk @ 791cad8, apps/desktop.c: item_menu_chosen() and ask_delete()"
    - "third_party/tinydesk @ 791cad8, src/widgets.c: td_msgbox() button order, the first-focusable rule, widget_key() for TD_WT_BUTTON"
    - "ports/bl616/tang_key.c: usage 0x4C (Delete) sent as ESC [ 3 ~"
  verification: "Read from the source; not exercised on hardware. Revised 2026-10-11 (core-log entry 10): folded in the boot.tdsh consequence from the retired TDESK-010. Revised 2026-10-13 (core-log entry 47): the card's folders moved under the shell's home, /root (cores, scripts, music, ae350, ble and demos, with ROMs in /root/data/nes), and the firmware's paths followed; the paths above are the new ones."

- record_id: TDESK-013
  kind: EXTERNAL
  topic_id: TDESK
  title: "TinyDesk v0.1.5: its port surface, Terminal backend and shell pin"
  status: VERIFIED
  verified_date: 2026-10-06
  statement: "TinyDesk v0.1.5 is tag v0.1.5 at commit feaf84130f03594845e5e9284817dca785b4d878, from github.com/tinydesk-project/tinydesk; its main branch carries two later documentation commits (docs/VALIDATION.md) that the release does not include. It is a terminal desktop: it draws overlapping text-mode windows with ANSI escape sequences, reads the keyboard and mouse back from the terminal, has no display hardware, and its core is portable C11. Its whole port surface is td_hal_t, four function pointers - read_byte returning the next byte or -1 without blocking, write returning the number of bytes accepted, millis, and sleep_ms - plus a context pointer. The Terminal app's td_term_backend_t has start(cols, rows), read, write, resize(cols, rows), user and set_user, and the upstream shell bridges pass the window's width from start() and resize() to the line editor through columns() (TDSH-004). It pins tinydesk-shell at 8456dd1 (TDSH-004), the same revision as this project's submodule. Against v0.1.4 the code this port builds changes only in include/tinydesk/td.h: TD_VERSION becomes 0.1.5 and TD_REPO_URL and TD_SHELL_REPO_URL point at tinydesk-project. v0.1.4 cut text at character boundaries (td_utf8_copy, td_utf8_pad, td_utf8_skip), kept the file name when the Editor saves, and reformatted every source with clang-format 16; its README lists TinyTang as a community port."
  consequence: "The port in ports/bl616/td_desktop_bl616.c is mostly a table of pointers over console calls this project already had, and the bridge in ports/bl616/td_bridge_bl616.c forwards the window width from start() and resize(). There is no second copy of the shell to keep in step. v0.1.5 needed no change to this port beyond the pins and the submodule URLs, which .gitmodules gives as tinydesk-project. Diffs across releases should be read after formatting both sides with the release's .clang-format, since otherwise the v0.1.4 reformatting hides the real changes."
  sources:
    - "tinydesk-project/tinydesk v0.1.5 (feaf841): include/tinydesk/td.h, include/tinydesk/td_hal.h (td_hal_t and 'This is the only thing a port has to provide.'), apps/td_apps.h (td_term_backend_t), RELEASE_NOTES.md, third_party/tdsh at 8456dd1"
    - "third_party/tinydesk commit 5ad7c45: 'the Terminal window gives the shell its width'"
  verification: "Built and running on this board since 2026-10-03: the desktop draws, opens windows, and its Terminal runs the shell; under v0.1.4 on 2026-10-05 the user confirmed the desktop, the Terminal, Files, the Editor's save, F12, and Castlevania from the Terminal. v0.1.5 was diffed against v0.1.4 and built into this firmware on 2026-10-06; upstream ctest 10/10 passed in a clean recursive clone; the user confirmed the console, the desktop, the Terminal, Files, F12, Castlevania and Phosphor (core-log entry 37). Revised 2026-10-11 (core-log entry 10): folded in the port surface from the retired TDESK-001 and the Terminal backend from the retired TDESK-012."

- record_id: TDESK-014
  kind: EXTERNAL
  topic_id: TDESK
  title: "Terminal's retained started state requires a port restart after desktop exit"
  status: VERIFIED
  verified_date: 2026-10-06
  statement: "In TinyDesk v0.1.5, terminal.c retains its static s_started across td_shutdown(). td_terminal_set_backend() calls ensure_vt(), which calls backend->start only when s_started is false. td_shutdown() restores the renderer's terminal state without resetting those app statics. This supports a persistent backend when its window closes, but reinstalling the backend after a port has stopped its task does not restart that task."
  consequence: "TinyTang ends its inner shell when the whole desktop exits to restore exclusive console ownership. It must explicitly start that bridge on every desktop entry rather than rely on td_terminal_set_backend(). tang_td_terminal_start does this idempotently and installs the backend; a failed task creation clears the redirect and makes the desktop command report failure and return to the console. The physical keyboard's later lack of console input was separately accompanied by a Bluetooth disconnect; USB echo worked and the redirect was cleared."
  sources:
    - "tinydesk-project/tinydesk v0.1.5 (feaf841): apps/terminal.c ensure_vt and td_terminal_set_backend; src/td.c td_shutdown"
    - "ports/bl616/td_bridge_bl616.c: backend_start, tang_td_terminal_start and td_bridge_bl616_stop"
    - "ports/bl616/td_desktop_bl616.c: desktop_run and cmd_desktop; tools/tests/test_terminal_lifecycle.sh"
  verification: "A host probe of the real upstream Terminal called start once across two backend installations. The lifecycle regression linked against the real upstream Terminal and BL616 bridge fails with the original startup and passes three reentries, keyboard/output rings, idempotent installation, graceful cleanup, failed allocation and retry with the fix. The user accepted the flashed restart fix and subsequent build; listen-only USB capture of a later desktop entry contains the fresh shell greeting and the successful diagnostic launcher, followed by desktop exit and a usable guarded console."

- record_id: TDESK-015
  kind: EXTERNAL
  topic_id: TDESK
  title: "Settings' Network button and the network tray launch an app by name"
  status: VERIFIED
  verified_date: 2026-10-07
  statement: "In TinyDesk v0.1.5, apps are found by the name they register with td_app_register(), and td_app_launch() does nothing when no app has that name. apps/settings.c's Network... button (x 1, y 15, beside Date & time... at x 16) calls td_app_launch(\"Network\"), as its Software update... button calls td_app_launch(\"Software Update\"). src/wm.c's taskbar also launches \"Network\" from its network tray, but draw_tray_net() draws that tray only when td_sysinfo()->net supplies a status callback. A button is as wide as its caption plus four columns."
  consequence: "This port leaves apps/network.c out (TDESK-008) and supplies no td_net_ops_t, so the tray never appears and the Settings button was the only way in, silently doing nothing. third_party/patches/tinydesk/0001-settings-bluetooth-button.patch, applied by scripts/apply-tinydesk-patches.sh at configure, makes that button Bluetooth... calling td_app_launch(\"Bluetooth\"), and moves Date & time... to x 18 because the longer caption is 16 columns wide; ports/bl616/td_bluetooth_app.c registers the app under that name. The Software Update window (core-log entry 50) used the same by-name launch without a patch, since its name already matched."
  sources:
    - "tinydesk-project/tinydesk v0.1.5 (feaf841): apps/settings.c on_network and launch; src/wm.c td_app_launch, draw_tray_net and taskbar_click; src/widgets.c td_button"
    - "third_party/patches/tinydesk/0001-settings-bluetooth-button.patch; tools/tests/test_tinydesk_patches.sh"
  verification: "On this board on 2026-10-07 with firmware f1b66ab-dirty.6090e46 the user confirmed the Bluetooth... and Date & time... buttons side by side and the Bluetooth window opening from Settings (core-log entry 53); TinyDesk's host suite passes 10 of 10 with the patch applied."

- record_id: TDESK-016
  kind: EXTERNAL
  topic_id: TDESK
  title: "The Editor's fixed buffers and the limits this port sets"
  status: VERIFIED
  verified_date: 2026-10-07
  statement: "In TinyDesk v0.1.5, apps/editor.c allocates its whole text buffer, malloc(TD_EDITOR_MAX + 1), and its undo history, TD_EDITOR_UNDO bytes of undone text plus 128 undo records, when the Editor opens, whatever the file's size, and frees both when it closes. The defaults are TD_EDITOR_MAX 16384 and TD_EDITOR_UNDO 6144, about 25 KB, and both may be set from the build. A file longer than TD_EDITOR_MAX opens read-only with 'File too large: read-only'; an edit that would take the text past it is refused with 'The file is full'; a single change larger than TD_EDITOR_UNDO stays in the text but cannot be undone, and the oldest undo steps are dropped first when the history is full. The upstream author confirmed this as expected in tinydesk issue #6 and suggested -DTD_EDITOR_MAX=8192 -DTD_EDITOR_UNDO=2048, leaving the issue open for an Editor that sizes its buffer to the file."
  consequence: "CMakeLists.txt sets TD_EDITOR_MAX=8192 and TD_EDITOR_UNDO=2048 for every translation unit, so the Editor takes about 12.8 KB instead of 25 KB; files over 8 KB open read-only, which leaves this project's scripts, playlists and configuration files editable. TinyDesk's test_history_limits pastes 10,001 bytes and so cannot pass at these limits; tools/tests/test_editor_limits.sh runs the rest of upstream's Editor tests at TinyTang's limits, read from CMakeLists.txt, with boundary checks in its place. When upstream sizes the buffer to the file, these limits become a ceiling rather than a fixed cost."
  sources:
    - "tinydesk-project/tinydesk v0.1.5 (feaf841): apps/editor.c TD_EDITOR_MAX, TD_EDITOR_UNDO, insert_text, the file load and the Editor's launch; tests/test_editor.c test_history_limits"
    - "github.com/tinydesk-project/tinydesk/issues/6, the author's reply of 2026-10-07T20:42Z"
    - "CMakeLists.txt; tools/tests/test_editor_limits.sh; tools/make_editor_test_files.py"
  verification: "On this board on 2026-10-07 with firmware 268021f-dirty.bab3b26 the user read System Monitor at 50 KB free with Files open and 38 KB with the Editor open on a 7,000-byte file, back to 50 KB on each close, against the 20 to 25 KB the Editor took before; the 7,000-byte file took an edit and kept it, and a 9,000-byte file opened read-only and stayed 9,000 bytes on the card (core-log entry 55)."

- record_id: TDESK-017
  kind: EXTERNAL
  topic_id: TDESK
  title: "The two fixed capacities that bound the app registry and the start menu"
  status: VERIFIED
  verified_date: 2026-11-03
  statement: "Two capacities in TinyDesk v0.1.5 are fixed numbers and neither reports being exceeded. td_app_register() holds at most TD_MAX_APPS descriptors, 16 unless the build sets it, and answers -1 past that in silence, so a later app never reaches the registry at all. The start menu separately lays its list into MENU_MAX, 20, and reserves three slots below the separator for the separator itself, 'Redraw screen' and 'Exit', so it draws at most MENU_MAX - 3 - <extra start items> apps; the callback that receives a chosen item's index offsets it by the number of registered apps, not the number drawn (src/wm.c, start_menu_chosen()), so an app count at or above that bound makes every entry after the apps land on the wrong branch. td_quit() has one caller in the whole desktop, the last start-menu entry, so a tail that cannot be chosen is a desktop that cannot be left."
  consequence: "Both limits are the port's to respect, and this port exceeds both: it registers 19 apps where upstream ships nine, and TD_MAX_APPS is raised to 24 in CMakeLists.txt for that reason (core-log entry 82). At 19 apps the menu drew only 17 of them and its 'Exit' computed an offset of -1 and did nothing, which is why the desktop could not be left until carried patch third_party/patches/tinydesk/0004-start-menu-exit.patch; the patch derives MENU_MAX from TD_MAX_APPS plus the extra items and the three fixed entries, and offsets by the count actually drawn. A port adding apps must check both: the registry's TD_MAX_APPS and the menu's capacity. tools/tests/test_tinydesk_patches.sh builds TinyDesk's suite at TD_MAX_APPS=24 so test_wm reaches this state at the size this port runs."
  sources:
    - "tinydesk-project/tinydesk v0.1.5 (feaf841): src/wm.c td_app_register(), td_app_count(), MENU_MAX, td_wm_toggle_start_menu(), start_menu_chosen(); include/tinydesk/td_config.h TD_MAX_APPS; src/td.c td_quit(); the only caller is wm.c's start_menu_chosen()"
    - "CMakeLists.txt: -DTD_MAX_APPS=24"
    - "third_party/patches/tinydesk/0004-start-menu-exit.patch; tools/tests/test_tinydesk_patches.sh"
  verification: "Read from the source at the pin. Confirmed on this board on 2026-11-03 (core-log entry 86): the start menu on firmware 5039b09-dirty.04ed790 listed all nineteen apps with 'Redraw screen' and 'Exit' below them, and Exit returned to the shell prompt; before the patch, Exit did nothing and TinyNode and About were absent from the menu. The host test fails on the pre-patch arithmetic and on a fixed MENU_MAX of 20, so the guarantee is carried by the test rather than by inspection."

- record_id: EXTCTL-001
  kind: EXTERNAL
  topic_id: EXTCTL
  title: "The versioned 0x10 register channel: layout, opcodes and statuses"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Legacy frame type 0x10 carries a versioned request and response channel. Requests are 15 bytes including the command byte: version 1, opcode, a 16-bit sequence, a 32-bit address, a 32-bit data field, and a CRC-16. Responses are 16 bytes including the command byte: version, the request's opcode with bit 7 set, a status byte, the sequence, the address copied from the request, a 32-bit data field, and a CRC-16. Opcodes are 0x00 capability query, 0x01 32-bit read, 0x02 32-bit write and 0x03 negotiated baud change; block writes use opcode 0x04 over frame type 0x12. Statuses are 0 success, 1 unsupported version, 2 unsupported opcode and 3 bad CRC. Capability bits are read32, write32, streaming, negotiated baud and validated block writes. Every field is big-endian, and the CRC is CRC-16/CCITT-FALSE - polynomial 0x1021, initial value 0xFFFF, no reflection, no final XOR - taken over the command byte and every payload byte before the CRC."
  consequence: "No part of this exists in the stock firmware or in nand2mario's cores; see EXTCTL-004. It is recorded here because it is the register-access contract of the Tang-Control family, and because an implementation of it is the only thing that would give TinyTang peek and poke."
  sources:
    - "Tang-Control, docs/extended-control-protocol.md: the version 1 request and response tables and the capability list"
    - "Tang-Control, utils/fpga_debug.h: FPGA_EXT_VERSION, FPGA_EXT_COMMAND, the opcode and capability enumerations, and the fpga_debug_result structure"
    - "Tang-Control, utils/fpga_ext_frame.h: fpga_ext_crc16_byte() and fpga_ext_packet_crc()"
  verification: "Read from the protocol document and the two headers. Not exercised: this project has no Phosphor core loaded and no implementation of the channel."

- record_id: EXTCTL-002
  kind: EXTERNAL
  topic_id: EXTCTL
  title: "Frame type 0x12: a validated multi-word write"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Frame type 0x12 writes between 1 and 64 consecutive 32-bit registers in one transaction. Its frame length is 12 plus 4 times the count, including the command byte, and its payload is version 1, opcode 0x04, a 16-bit sequence, a word-aligned first address, a count byte, the register values in address order, and a CRC-16 over the command byte and every preceding payload byte. The FPGA applies none of the words unless the CRC, version, opcode, count, frame length and alignment are all valid, and then writes them in address order. The reply is an ordinary 0x10 response whose opcode field is 0x84 and whose data field carries the word count; status 2 reports an invalid opcode, count, length or alignment."
  consequence: "This is the mechanism for updating a block of registers atomically, which is what a display bank commit needs. The absolute rule that nothing is applied unless everything validates is the part worth carrying forward: a partially applied register block would be a rendering fault with no error to point at."
  sources:
    - "Tang-Control, docs/extended-control-protocol.md: the block-write section"
    - "Tang-Control, utils/fpga_debug.h: FPGA_BLOCK_COMMAND 0x12 and FPGA_EXT_BLOCK_MAX_WORDS 64"
    - "Tang-Control, utils/fpga_ext_frame.h: FPGA_EXT_BLOCK_HEADER_LENGTH and fpga_ext_block_payload()"
  verification: "Read from the document and the headers. Not exercised here."

- record_id: EXTCTL-003
  kind: EXTERNAL
  topic_id: EXTCTL
  title: "Frame type 0x11: a stop-and-credit byte stream"
  status: VERIFIED
  verified_date: 2026-10-23
  statement: "Frame type 0x11 carries a byte stream with explicit flow control. A request payload is version, flags, a stream ID, a 32-bit byte offset, a 16-bit data length, the data, and a CRC-16. Flags are start 0x01, data 0x02, end 0x04 and cancel 0x08; data frames carry at most 1024 bytes. After consuming each frame the FPGA replies with a status, the echoed flags and stream ID, the next expected byte offset, a receive credit value and a CRC-16. The sender does not transmit the next frame until that acknowledgement arrives. Start resets the expected offset to zero, and end and cancel carry no data. An acknowledgement is occasionally lost in transit while the frame itself lands: the core then answers a resend of that same frame with status 2 and the already-advanced next offset and credit, so the offset, not the status byte, is what says whether the data is in."
  consequence: "This is how a host feeds a core that cannot keep up, without extra wiring: the core's own acknowledgement provides back-pressure. It is the mechanism a file-streaming command needs, and note that the acknowledgement carries the next expected offset, so a lost or reordered frame is detectable rather than silently absorbed. A sender that treats a non-zero status as fatal, without comparing the offset, will abort a whole transfer over one lost acknowledgement: TinyTang's Phosphor player stream stopped 220 to 230 KB into an 845 KB image for exactly that reason, at both 2 and 5 Mbaud, until the sender retried the frame behind a core-ID probe and accepted a reply whose next offset matched the offset the frame ended at."
  sources:
    - "Tang-Control, docs/extended-control-protocol.md: the stream frames section"
    - "Tang-Control, README.md: the stream and bench commands, and utils/fpga_stream.cpp and fpga_file_stream.cpp as their implementation"
  verification: "Read from the document and the README. Revised 2026-10-23 (core-log entry 33): exercised on this board by streaming TinyPhosphor's resident player to the Phosphor core; an acknowledgement went missing roughly every 220 KB, at both 2 and 5 Mbaud, and the resend was answered with status 2 and the advanced offset, which the sender now accepts. With that, an 844,964-byte image streamed in about 9 s and the track played with 0 underruns."

- record_id: EXTCTL-004
  kind: EXTERNAL
  topic_id: EXTCTL
  title: "Only the Phosphor core implements the extended protocol"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Tang-Control states that caps, peek, poke and baud require a Phosphor core loaded, because the extended 0x10 protocol is implemented only by that core. Its README lists this among its gotchas. For comparison, this project's nestang tree handles frame types 0x01 through 0x0d and sends every other type to a default branch that consumes the payload and returns without action."
  consequence: "The register-access channel is not a property of the board's UART; it is a property of the FPGA design. TinyTang loads nand2mario's cores, which do not implement it, so peek and poke are unavailable here regardless of BL616 firmware - and would become available by loading a Tang-Control-family core rather than by writing anything in TinyTang."
  sources:
    - "Tang-Control, README.md: gotcha 2, 'caps/peek/poke/baud need a Phosphor core loaded'"
    - "nestang, src/iosys/iosys_bl616.v: the RECV_PARAM case covering 3 through 0x0c and the default branch that consumes unknown commands"
  verification: "The nestang half is read directly in this project's tree. The Phosphor half is Tang-Control's own statement and was not reproduced here."

- record_id: EXTCTL-005
  kind: EXTERNAL
  topic_id: EXTCTL
  title: "A transaction must hold the shared link across its response"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Tang-Control's debug header states the rule directly: serialise complete request and response transactions across every protocol that shares the FPGA UART, and hold the lock until the matching response arrives. It notes that protecting only the transmit bytes permits another packet to overtake the outstanding response. Its implementation drains any stale response before sending, assigns a sequence number from 1 upward and never 0, and matches version, opcode, sequence and address before accepting a reply."
  consequence: "This project's transport releases its lock between sending and waiting, which is safe today only because a single command waits for a response while every other sender is fire-and-forget, and because the response parser discards non-matching frames. That is a property of the current callers rather than of the transport, so it is written down here before someone adds a second responder. The sequence and match-before-accept rules are also worth adopting if the register channel is ever implemented."
  sources:
    - "Tang-Control, utils/fpga_debug.h: the comment above fpga_link_acquire()"
    - "Tang-Control, utils/fpga_debug.cpp: transaction_locked(), next_sequence, and the drain of response_ready before each send"
  verification: "Read from the header and the implementation. This project's own lock discipline is as described, which is why the rule is recorded rather than assumed satisfied."

- record_id: PHOS-001
  kind: EXTERNAL
  topic_id: PHOS
  title: "The Phosphor audio loader: layout, codecs and scope"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Tang-Control provides the filesystem and playlist layer for the Phosphor core. The core image goes at cores/console138k/phosphortang.bin and audio and playlists under music/. Phosphor appears in the main menu with the submenu header 'Phosphor - Audio Player'. Single-file playback decodes on the AE350 using Rockbox's codecs, taking the format from the file's contents rather than its name and covering MP3, WAV, FLAC, MP2, Ogg Vorbis, Opus, AAC, ALAC, WavPack, WMA, AC-3 and TTA. Playlists remain limited to WAV and FLAC."
  consequence: "This is the contract a music player on this board would follow, and it is the one place where the AE350 soft core does the work rather than the fabric. It also explains what music/ and phosphortang.bin are doing on the card this project runs from."
  sources:
    - "Tang-Control, docs/phosphor-loader.md: the SD-card layout and codec sections"
    - "Tang-Control, core/tangpsx.cpp and core/phosphor.cpp: the loader and menu implementations"
  verification: "Read from the loader document. Not exercised here; the card does carry a music/ directory and phosphortang.bin, which is consistent but not a test."

- record_id: PHOS-002
  kind: EXTERNAL
  topic_id: PHOS
  title: "The playlist profile: syntax, normalisation and hard limits"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Both .m3u and UTF-8 .m3u8 are accepted in the VLC extended form - an optional #EXTM3U line, #EXTINF with a duration and title, then the track path. Entries may mix WAV and FLAC and extension matching is case-insensitive. Track paths resolve relative to the playlist's own directory; forward and backward slashes, dot components and bounded parent components are normalised without allowing a path to escape the filesystem root; repeated paths stay repeated. Blank lines, comments, LF or CRLF endings and an optional UTF-8 byte-order mark are accepted. A playlist holds at most 255 tracks, a source line is limited to 512 bytes and a resolved path to 255 bytes. URLs, HLS playlists, nested playlists, missing files and unsupported formats are rejected before playback begins. #EXTINF supplies display metadata only: advancement follows the player's reported state, never the tagged duration."
  consequence: "A bounded, pre-validated playlist is what lets the loader start playing without discovering a problem mid-track. The rule that #EXTINF never drives advancement is the one most likely to be got wrong by a reimplementation."
  sources:
    - "Tang-Control, docs/phosphor-loader.md: the VLC M3U compatibility profile section"
    - "Tang-Control, core/m3u_playlist.cpp and tests/m3u_playlist_test.cpp"
  verification: "Read from the document and the implementation's test coverage. Not exercised here."

- record_id: PHOS-003
  kind: EXTERNAL
  topic_id: PHOS
  title: "Metadata precedence, and how display text is reduced to ASCII"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "A track's displayed album, artist and title prefer FLAC comments - ALBUM, then ALBUMARTIST with ARTIST as its fallback, then ARTIST, then TITLE - falling back to the playlist name and #EXTINF text. WAV files use the RIFF LIST/INFO fields IPRD, IART and INAM when present. The panel shows exactly those three values. Display text is decoded as UTF-8 and reduced to the core's bounded ASCII font: typographic quotes, apostrophes, dashes, non-breaking spaces and ellipses are normalised to readable ASCII, and any other unsupported code point becomes a single question mark."
  consequence: "The one-to-one substitution rule matters: an unsupported code point must not change the character count, because the FPGA's text layout is positional. This is the same problem this project faces in its own text page, where the font is a fixed 128-entry bitmap table."
  sources:
    - "Tang-Control, docs/phosphor-loader.md: the metadata and artwork paragraph"
    - "Tang-Control, core/phosphor_metadata.cpp and tests/phosphor_metadata_test.cpp"
  verification: "Read from the document and the test coverage. Not exercised here."

- record_id: PHOS-004
  kind: EXTERNAL
  topic_id: PHOS
  title: "How a FLAC track is sent, and how tracks join without a gap"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "A native FLAC track is transmitted as the fLaC marker, then STREAMINFO marked as the last metadata block, then the unchanged audio frames. The core skips every other metadata block, so large PICTURE or PADDING blocks do not delay a track's first frame over the UART, while the display side still reads them from the SD file. Each playlist entry is its own stream session. When the core advertises gapless append in capability bit 7, the loader starts the next entry as soon as the player reports its draining state - state 7 - rather than waiting for the FIFO to empty, and the core plays the new session's first sample on the sample period after the previous track's last, so same-rate tracks are sample-contiguous. The last entry still waits for completion, and older cores fall back to a completion handover."
  consequence: "Two separable ideas worth carrying forward: reordering a container's metadata so the payload can start sooner, which applies to any streaming format, and using a capability bit to decide between a fast handover and a safe one, which is how a new protocol stays compatible with an older core."
  sources:
    - "Tang-Control, docs/phosphor-loader.md: the FLAC and gapless paragraphs"
    - "Tang-Control, README.md: capability bit 7 as gapless append in the extended protocol's documented set"
  verification: "Read from the document. Not exercised here."

- record_id: PHOS-005
  kind: EXTERNAL
  topic_id: PHOS
  title: "Cover art: baseline JPEG, 92x92 RGB332, committed atomically"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Album art is taken from a FLAC front-cover PICTURE block when present and otherwise from a placeholder. Baseline JPEG covers are centre-fitted to 92x92 pixels in RGB332 on the BL616 and uploaded to an inactive FPGA bank before a single atomic artwork commit. Metadata and artwork work runs independently of the audio stream. The relevant registers named in the document are the audible-stream register 0xa4, and playback is driven by the FPGA's own player state."
  consequence: "This is why Tang-Control's build pulls in the SDK's TJpgDec sources and sets LV_USE_SJPG: the decoder is the only part of LVGL it uses. A reimplementation would need a baseline JPEG decoder and would still have to respect the inactive-bank-then-commit rule."
  sources:
    - "Tang-Control, docs/phosphor-loader.md: the artwork paragraph"
    - "Tang-Control, CMakeLists.txt: TJPGD_DIR into the SDK's lvgl/extra/libs/sjpg, and the LV_USE_SJPG definition"
  verification: "Read from the document and the build file. Not exercised here."

- record_id: PHOS-006
  kind: EXTERNAL
  topic_id: PHOS
  title: "The merged core's FPGA player is a raw-PCM sink, so every file goes through the AE350"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "In Tang-Phosphor's merged image (src/tang_phosphor_top.sv) the audio player is pcm_sink, which plays incoming bytes as signed 16-bit stereo samples and parses no container: the AE350 strips the WAV header itself before playing (platform_ae350.c, play_output). Its rate is play_rate, the AE350's last AE350_PLAY_RATE write, latched at stream start. Register 0xc0 (cpu_mode) routes the BL616's stream either to the AE350 (1) or straight to pcm_sink (0), and the core comes up with it at 0."
  consequence: "A WAV streamed with cpu_mode 0 sounds right only by accident -- it is raw PCM after a 44-byte header that plays as 11 samples (441011 for a 441000-sample file) -- and at the wrong pitch once the AE350 has set another rate: on 2026-10-05 a 44.1 kHz WAV played at 48 kHz straight after a 48 kHz Opus file. So TinyTang plays every file through the resident AE350 player and has no direct-stream command. The FPGA-native FLAC decoding and gapless handover of PHOS-004 belong to Tang-Phosphor's deployment core, not to this image; playlists on the merged core would also have to go through the AE350."
  sources:
    - "Tang-Phosphor a22ec9c, src/tang_phosphor_top.sv: the pcm_sink instance, play_rate(cpu_play_rate), and the cpu_mode multiplexers on register 0xc0"
    - "Tang-Phosphor a22ec9c, src/audio/pcm_sink.sv: rate <= play_rate at stream start"
    - "Tang-Phosphor a22ec9c, software/rbhost/host/platform_ae350.c: play_output() skipping the 0x2e-byte WAV header"
  verification: "Seen on this board on 2026-10-05: 441011 samples for the 1764044-byte test WAV streamed with cpu_mode 0, and the pitch change the user heard after Opus; through the AE350 the same file plays 441000 samples at 44.1 kHz after Opus at 48 kHz, which the user confirmed by ear."

- record_id: PHOS-007
  kind: EXTERNAL
  topic_id: PHOS
  title: "The resident AE350 player hangs before its first decode in some image layouts"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "Tang-Phosphor commit 1b313fe let a streamed player be built with no embedded input, which shifted everything after the input 16 bytes from the layout qualified in its entry 43. Built that way (863748 bytes, CRC 3d762d13) the player receives the whole file -- its log reads 'stream rx <size> first <magic>' -- and then never logs again: the loader stays in RUN, the RAM bridge counts ERROR responses with the first at address 0x00000000, and the bridge trace shows line fills at the top of the stack, then a fill at address 0, then fetches from the program entry at 0x40000000. With the code unchanged, 0 and 32 bytes of padding hang on every run and 16 and 48 bytes play on every run, so the trigger is the image layout and not the empty input entry. Instrumenting the player to find the faulting step moves its code and the hang disappears, even with the data layout matched to 32 bytes, and working runs also record ERROR responses from address 0."
  consequence: "Tang-Phosphor's software/rbhost/Makefile now reserves 16 bytes where a streamed player's input would go, restoring the layout qualified on hardware; that player (863764 bytes, CRC ef1502ed) passes the twelve-format sweep. It is a workaround, and any change to the player can move the layout and bring the hang back. The signature to recognise it by is the log stopping after 'stream rx' with the loader still in RUN (0x4020), a nonzero bridge error count (0x40b4) and a first error address of 0 (0x40c0). Finding the cause would start from a trap handler recording mcause, mepc and mtval in the program result words, since today a fault wedges the AE350 silently."
  sources:
    - "Tang-Phosphor 1b313fe, software/rbhost/Makefile: the stream-mode input change"
    - "Tang-Phosphor src/ae350/ae350_exts_regs.sv: the loader state, log, bridge counter and bridge trace registers read here"
  verification: "Reproduced on this board on 2026-10-05 over TinyTang's phosphor command: the unpadded player hung on three runs and a 32-byte-padded one on one; 16- and 48-byte-padded players played on every run, and the Makefile-built player passed the full sweep. The cause was not found."

- record_id: PHOS-008
  kind: EXTERNAL
  topic_id: PHOS
  title: "The qualified resident player image, and the stale one left in Tang-Phosphor's build directory"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "Tang-Phosphor's fixed Makefile (entry 69, 9e6f183) builds the resident AE350 player as 863764 bytes with CRC-32 ef1502ed, payload CRC-32 d8ea32ff, load and entry 0x40000000: make -C software/rbhost bench-universal BENCH_NAME=resident, with ~/.cache/tangcore-dev/toolchain/bin on PATH, since riscv64-unknown-elf-gcc (Xuantie-900 elf newlib V2.6.1, GCC 10.2.0) is not on the default PATH and the build fails with 'No such file or directory' without it. The image found in build/rbhost/bench/resident.tpi before that rebuild was dated 2026-10-02 and was 863748 bytes, CRC-32 3d762d13: the layout that hangs (PHOS-007)."
  consequence: "build/ is ignored by Tang-Phosphor's git, so a player sitting there says nothing about the tree it came from. Rebuild it and check the size and CRC before streaming it, over one-wire or onto the card. The rebuild reproduced entry 69's image byte for byte, which also confirms the build is deterministic."
  sources:
    - "Tang-Phosphor core-log entry 69 and software/rbhost/Makefile at 9e6f183"
    - "The rebuild on 2026-10-05: tools/ae350_run.py pack's report and zlib.crc32 of the output"
  verification: "Rebuilt on 2026-10-05 and played on this board over one-wire (TOOL-013), completing with zero underruns. Revised 2026-10-23 (core-log entry 33): this is Tang-Phosphor's player, not TinyPhosphor's. TinyPhosphor's own resident image is 844,964 bytes with `.tpi` SHA-256 cb77d0d309e143e7457614573749dea86fd4c31acd9a58cca6abd02db0afbeca and payload CRC-32 7c007b8b, built with `make bench-ondemand BENCH_NAME=tinyphosphor` (TinyPhosphor core-log entry 14). Streaming Tang-Phosphor's 863,764-byte image to a TinyPhosphor core loads it and leaves the loader in RUN with the program hung before it asks for a track, so the size and CRC must be checked against the core's own project. Since core-log entry 34 TinyTang deploys the player as an ELF: `ports/bl616/phosphor/ae350_play.cpp` parses it with the same ELF reader `ae350run` uses and builds the boot ROM's TPI1 header from its single loadable segment, so the card needs no pack step and the core still receives the same image."

- record_id: PHOS-009
  kind: EXTERNAL
  topic_id: PHOS
  title: "Stopping a track on the merged core's pcm_sink, and what its counters report"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "pcm_sink.sv takes a stream's samples into a 2048-sample FIFO (FIFO_ADDRESS_WIDTH 11, not the 16384 docs/debug-registers.md gives for 0x64), fed by ae350_play_stream.sv's 512-entry queue, whose entries (data, start, end, cancel) leave strictly in order. Only the AE350 player can queue a cancel; the BL616 can restart the AE350 (0x43f0) and pause the sink (0x78 bit 0, which stops consumption and outputs silence), and neither clears the sink, which remains in its playing state with what was queued. Unpaused and empty in that state it counts an underrun every sample period; paused and full it accepts nothing, so the next track's START, queued behind the old samples, never arrives. The FIFO and the byte assembler clear only on a START or cancel. The underrun count at 0x6c is cleared only by the core's reset, although the register map describes it as per stream. 0x30 counts STARTs since the core loaded. 0x8c and 0x90, elapsed and duration, are tied to 0."
  consequence: "ports/bl616/phosphor/phosphor_player.cpp stops a track by pausing the sink and restarting the AE350, and at the next play unpauses until the stale tail has drained (0x64 at 0 and 0x68 still), pauses again, and lifts the pause when 0x30 moves; it reports underruns as the difference from the start of the track. The drained tail, at most about 58 ms of the old track, is heard at the start of the next play. Elapsed time is computed from 0x68 and 0x70, and a track's duration is not available from the core, which bounds the TinyDesk Phosphor app's progress display."
  sources:
    - "Tang-Phosphor src/audio/pcm_sink.sv, src/ae350/ae350_play_stream.sv, src/ae350/ae350_subsystem.sv, src/stream/stream_debug_sink.sv and docs/debug-registers.md"
  verification: "On this board on 2026-10-05: with the sink held paused across the next load, the track never started and the stuck queue read 0x64 = 2048 with 0x30 unmoved; unpausing drained 2562 samples. Without the hold, a track after a stop reported 168717 underruns. With drain and hold, tracks after a stop and after a replacement played with 0 underruns, and the format sweep passed (core-log entry 27)."

- record_id: PHOS-010
  kind: EXTERNAL
  topic_id: PHOS
  title: "A song loads silently while the whole file is sent"
  status: VERIFIED
  verified_date: 2026-10-06
  statement: "phosphor play and the Phosphor app send the whole file to the resident AE350 player before the first sample plays. A 4,387,971-byte MP3 was sent in 16,064 ms, about 3.7 s per MB, and then played at 44.1 kHz with no underruns; a 5,794,918-byte MP3 also plays. File names with spaces play, from the console with a quoted path and from the app."
  consequence: "With the short test files the load took under four to seven seconds and went unnoticed; with whole songs the app sits on 'loading' long enough to look broken, which is what was first taken for a file-name problem. Two follow-ups: report the load's progress in phosphor status and the app, since the player knows how many bytes it has sent, and find the file size at which the AE350's memory runs out, since it holds the whole file."
  sources:
    - "phosphor status on this board, 2026-10-06"
  verification: "Measured on this board on 2026-10-06; the user then played several more songs from the app and all started after the wait (core-log entry 39)."

- record_id: PHOS-011
  kind: EXTERNAL
  topic_id: PHOS
  title: "cpu_mode has its own register at 0xa8 from Tang-Phosphor register ABI 1.8"
  status: VERIFIED
  verified_date: 2026-10-06
  statement: "Tang-Phosphor's merged core routes the BL616 stream to the AE350 loader when bit 0 of 0xa8 is set and to the FPGA player when it is clear; 0xa8 reads back, powers up clear, and register 0x04 reads 0x00010008 (ABI 1.8) from that change on. Before ABI 1.8, the state PHOS-006 records at a22ec9c, cpu_mode was bit 0 of 0xc0, which is also the PMOD socket control word (PMOD-004), so writing 0xc0 = 1 to select the AE350 also held the renderer and released both sockets, and declaring the sockets with bit 0 clear deselected the AE350. A core older than ABI 1.8 ignores a write to 0xa8."
  consequence: "ports/bl616/phosphor/ae350_play.cpp reads 0x04 and refuses a core whose ABI is not 1.8 or later, with the error 'core register ABI older than 1.8; rebuild Tang-Phosphor', because an older core would play the file's bytes raw; it then writes 0xa8 = 1 on every play rather than only when it restarts the loader, so the route is reasserted even if something cleared it between tracks."
  sources:
    - "Tang-Phosphor b7ec367: src/debug/debug_regs.sv, src/tang_phosphor_top.sv, tests/debug_regs_tb.sv, docs/debug-registers.md; its core-log entry 71"
    - "ports/bl616/phosphor/ae350_play.cpp: REG_ABI, REG_ABI_CPU_MODE and REG_CPU_MODE"
  verification: "On this board on 2026-10-06 with firmware f8d6fdf-dirty.43c548f and the ABI 1.8 core, 0x04 read 0x00010008, 0xa8 read 1 during and after playback, and two plays of test.mp3 each completed at 441000 samples with zero underruns; the user heard the tone (core-log entry 45)."

- record_id: PHOS-012
  kind: EXTERNAL
  topic_id: PHOS
  title: "The resident AE350 player's track-handover contract and status words (unqualified)"
  status: INFERRED
  verified_date: 2026-10-07
  statement: "In Tang-Phosphor's resident gapless player experiment (step 3 of its entry 75 plan, built with BENCH_STREAM=2 by make -C software/rbhost bench-ondemand) the player never returns after a track. It extends the file-request mailbox at 0x4074, 0x4078 and 0x407c (USER(13..15)) so that a request of length 0 is a question selected by its offset and answered by the BL616 as one four-byte stream session, least significant byte first: 0 SIZE answers the current file's size, as the committed on-demand player already uses; 1 NEXT makes the BL616's queued track current and answers its size, 0 while nothing is queued, or 0xffffffff (STOP) when a stop is pending; 2 POLL answers 1 when a stop is pending and otherwise 0. A pending stop is answered once, to whichever of NEXT and POLL asks first. The player asks NEXT about every 50 ms while idle and POLL every 100 ms while decoding, keeps one request outstanding, reads each track in 64 KiB chunks at the file's own offsets, and longjmps out of the codec on a stop. It publishes its state in its result words: USER(0) at 0x4040 the marker 0x52455331 (RES1), USER(1) at 0x4044 tracks begun, USER(2) at 0x4048 tracks finished, USER(3) at 0x404c the latest finished track's samples, and USER(4) at 0x4050 that track's decode status, TRACK_ABORTED for a stopped one; a track counts as finished once all of it has been handed to the FPGA player. Same-rate tracks share one open play stream and so follow without a gap; a track at another rate waits for the stream to end and opens a new one."
  consequence: "While a resident player runs, the loader result at 0x402c is no longer a track's result, since the program does not return; a track's outcome is read from 0x4050 and its completion from 0x4048. The SIZE question is the only part of this contract in committed firmware (core-log entry 47); NEXT, POLL, STOP and the status words exist only in this record now, so a revival re-implements them on both sides from it and Tang-Phosphor remains the owner of the player's side."
  sources:
    - "Tang-Phosphor working tree on 2026-10-07 at 7cf9ede: software/rbhost/host/platform_ae350.c (uncommitted), software/ae350/include/ae350_request.h, and the untracked docs/experiment-resident-player.md"
    - "TinyTang working tree on 2026-10-07 at 515969c: ports/bl616/phosphor/ae350_file_server.h and .cpp (uncommitted, discarded in core-log entry 52)"
  verification: "Inferred by reading both uncommitted working trees on 2026-10-07. Neither side was built, swept or run on hardware, and neither tree was committed, so these sources cannot be re-read; treat every value here as a design to re-verify, not a measured contract."

- record_id: PHOS-013
  kind: EXTERNAL
  topic_id: PHOS
  title: "BL616-side lessons from the discarded resident gapless player experiment"
  status: INFERRED
  verified_date: 2026-10-07
  statement: "TinyTang's half of the PHOS-012 experiment settled these points in design. Residency is the loader in RUN (0x4020 bits 7:0 = 0x03) together with RES1 at 0x4040; neither alone suffices, because a trap and an ordinary program also leave the loader state and result words behind. The player is sent only when it is not resident, and after sending, the BL616 waits up to 2 s for RES1 before reading any counter, so it does not read a previous program's result words. A track is numbered as tracks begun plus one, read just before it is queued, and is over when tracks finished reaches that number, compared as a signed 32-bit difference for wraparound; this keeps a stopped track's late finish, published after the next track is queued, from passing for the new one. A stop pauses the sink at once (0x78 bit 0), clears the queued track, sets the pending stop, and serves the mailbox until the player takes it, so the player stays loaded; a player that has not taken the stop in 2 s is halted by the AE350 restart (0x43f0) as before. The file server keeps copies of the current and queued paths, since the caller's buffers change between tracks. One defect was found in review and not fixed: when a resident player is already running but the BL616 did not start it in this boot, for example after a BL616 reset with the FPGA left running, the mailbox baseline is never taken and stays 0, so a stale sequence in the mailbox would be served as a new request."
  consequence: "A revival of the resident player should carry these rules over and take the mailbox baseline whenever it finds a player it did not start. Tang-Phosphor's own notes set the order of work: the resident start failure of PHOS-007 is unexplained and a player that never returns exercises the RAM path far longer, so its RAM bridge experiment should be settled first; a rate change between tracks restarts the stream muted and must be reconciled with the I2S2 path's muted rate transition (Tang-Phosphor entry 78); and qualification needs both repositories together, the format sweep, a time to first sample against entry 76's 2.7 s, and a gapless check across same-rate tracks. Tang-Phosphor entry 76's on-demand player, served by TinyTang since core-log entry 47, remains the qualified one."
  sources:
    - "TinyTang working tree on 2026-10-07 at 515969c: ports/bl616/phosphor/phosphor_player.cpp (player_resident, stop_track, start_track, poll_track) and ae350_file_server.cpp (uncommitted, discarded in core-log entry 52)"
    - "Tang-Phosphor's untracked docs/experiment-resident-player.md, Open points, read on 2026-10-07"
  verification: "Inferred by code review of the uncommitted working tree on 2026-10-07; never built, deployed or tested. The baseline defect was found by reading start_track against ae350_file_server_begin, not by observation."

- record_id: PROV-001
  kind: EXTERNAL
  topic_id: PROV
  title: "The family lineage, as the user states it"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Stated by the user on 2026-10-03 as the official lineage. nand2mario's TangCore project is the origin: Tang-Phosphor and Tang-PSX were started from it. Tang-Control is a fork of that same repo, made to add peek and poke and the one-wire and two-wire debug arrangements. On top of that the family uses a DDR3 IP block, TinyDesk, CERN's colibri library as a reference, and what the user first recalled as nand2mario's memory module."
  consequence: "This is the attribution chain to check against, and it is why the TCTL records look past Tang-Control to nand2mario rather than treating the fork as an origin. Both open links were closed the same day: the remembered memory module is nand2mario's bit-banged GPIO JTAG programmer, already vendored here and recorded as TOOL-007, not memory code; and colibri's licence is CERN-OHL-W-2.0, not MIT (PROV-003). Tang-PSX is also being archived - backed up and kept, not deleted - which leaves Tang-Phosphor as the surviving core project in day-to-day use and makes Tang-PSX's own reference historical rather than live; the records that bear on this firmware are harvested as PSX-001 through PSX-006."
  sources:
    - "Project statement recorded with the user, 2026-10-03"
    - "nand2mario/tangcore README.md: 'TangCore firmware is licensed under Apache 2.0. Each core maintains its original license - please check individual core directories for details.'"
    - "Tang-Control README.md line 3: 'This repo is a fork of nand2mario's firmware-bl616' (https://github.com/nand2mario/tangcore)"
  verification: "The TangCore origin and the Tang-Control fork are confirmed in the trees, and the split licence (firmware Apache-2.0, cores per-directory) is in nand2mario's README. The DDR3 configuration is Apache-2.0 values from Sipeed's TangMega-138K-example design while the generated controller is Gowin EDA vendor IP, and TinyDesk is the two MIT submodules. The memory module resolved to the JTAG programmer by the user's correction of 2026-10-03, and colibri's licence was read from the port's own NOTICE and LICENSES/ directory."

- record_id: PROV-003
  kind: EXTERNAL
  topic_id: PROV
  title: "colibri: CERN's VHDL common library, and the SystemVerilog port of it"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "colibri is CERN's open-source, vendor-independent, fully verified VHDL common library, developed by the EP department to standardise FPGA designs across the organisation and released publicly in 2026. It lives at gitlab.cern.ch/colibri/colibri, mirrored at gitlab.com/colibri-cern/colibri. For SystemVerilog work there is an unofficial port at github.com/kavierim/colibri-sv, which CERN has not endorsed and which pins itself to upstream commit 3fa784121ccea86d9e65b2e0dc08d2a3327f5f2f on colibri-cern/colibri. That port is written for Verilator and free EDA tooling and ships an AGENTS.md, a CONVENTIONS.md, docs with a module template and playbooks, sim testbenches, fv/ formal material, a sysml/ requirements model, Python behavioural models, and a Yosys ASIC smoke script; it is new and small, with two stars and a last push of 2026-09-30. The licence is CERN-OHL-W-2.0, the weakly reciprocal CERN Open Hardware Licence, not MIT, held in LICENSES/; the port's NOTICE declares itself a modification of the library's Covered Source made under section 3 of that licence."
  consequence: "Read the port, not the VHDL, when working on this project: it is in the language this family writes, it targets the free toolchain already in use here (Verilator, Yosys, the OSS CAD Suite), and it is the only one of the two aimed at agents at all - it ships an AGENTS.md and a conventions document. The original stays the authority on intent and currency, because the port is unofficial and pinned, so it lags upstream and carries one translator's choices. The licence covers both and is unchanged by any of this: no colibri code is in this tree, nothing is owed today, and the weak reciprocity applies from the first copied module - including from the port, which is itself Covered Source modified under section 3. CERN-OHL-W-2.0 is not interchangeable with the Apache-2.0 and MIT licences this project otherwise runs on."
  sources:
    - "CERN colibri project: https://gitlab.cern.ch/colibri/colibri (mirror https://gitlab.com/colibri-cern/colibri)"
    - "kavierim/colibri-sv: README.md, AGENTS.md, and its pinned upstream line naming commit 3fa784121ccea86d9e65b2e0dc08d2a3327f5f2f"
    - "kavierim/colibri-sv: LICENSES/CERN-OHL-W-2.0.txt and NOTICE, the port's own licence declaration"
    - "CERN EP department announcement and the FPGA Developers' Forum material on colibri, 2024-2026"
    - "Project statement recorded with the user, 2026-10-03: that future agents will reference it"
  verification: "The licence and the upstream pin were read from the port's own NOTICE, LICENSES/ directory and AGENTS.md, and the project, mirror and port were all confirmed to exist. The library is not present in this tree: no colibri source is vendored here."

- record_id: PROV-005
  kind: TOOLCHAIN
  topic_id: PROV
  title: "MIT with thirteen Apache-2.0 files, the TangCore lineage, and what the notices must keep true"
  status: VERIFIED
  verified_date: 2026-10-06
  statement: "TinyTang's own code is MIT (LICENSE). Thirteen files are Apache-2.0, with the text at LICENSES/Apache-2.0.txt: ports/bl616/tang_jtag_programmer.c, nand2mario's Gowin JTAG programmer (TOOL-007; in Tang-Control's history 9 of its 10 commits are his), whose header gained a comment pointing at that text because its original sentence pointed at the root LICENSE of the tree it was written in; and ae350_play.cpp, ae350_play.h, flac_stream_prefix.h, fpga_debug.cpp, fpga_debug.h, fpga_ext_frame.h, fpga_file_stream.cpp, fpga_file_stream.h, fpga_stream.cpp and fpga_stream.h in ports/bl616/phosphor/ with tools/tests/fpga_ext_frame_test.cpp and flac_stream_prefix_test.cpp, whose every Tang-Control commit is this project's author's. Tang-Control is this project's author's fork of nand2mario's TangCore firmware-bl616 (66 of its commits are his), and TinyTang started from its board layer, so TinyTang descends from TangCore: its board knowledge was learned there, the BL616-to-core UART protocol is his design read from nestang (PROT-001), and the NES core is his nestang carried as patches. No other TangCore source file is in the tree. THIRD_PARTY.md names that lineage, the vendored programmer with openFPGALoader behind it, both TinyDesk submodules at their pinned MIT commits, nestang's iosys_bl616.v read as a specification but not copied (GPL-3.0), the Bouffalo SDK and the components linked from it (TOOL-016), and colibri (PROV-003). The project licence was Apache-2.0 when LICENSE and THIRD_PARTY.md were added on 2026-10-03 and changed to MIT the same day, at the user's preference for MIT unless Apache-2.0 was required."
  consequence: "Apache-2.0 was never required: it is permissive, so an Apache-2.0 file may sit inside an MIT project provided it keeps its notices and licence text. Choosing MIT gives up Apache-2.0's express patent grant, and means GPL-3.0 gateware from Tang-Phosphor cannot be copied into this tree. The sentence in THIRD_PARTY.md that must stay true is the one about the core UART protocol: it was read from a GPL-3.0 source as a specification and reimplemented, and that is what keeps a GPL-3.0 reading from becoming an unlicensed copy. Any file vendored from here on needs a line in THIRD_PARTY.md and a record here. The README once called TinyTang 'from-scratch' and said it did not 'inherit from TangCore', which was inaccurate; since 2026-10-06 README.md and THIRD_PARTY.md state the lineage and every Apache-2.0 file with its author. The Phosphor files are the project author's own and could be relicensed to MIT if ever wanted; until then they keep Apache-2.0."
  sources:
    - "This project's LICENSE, LICENSES/Apache-2.0.txt, README.md, THIRD_PARTY.md and the headers of the thirteen files"
    - "git log --follow in /run/media/vash/GIT/Tang-Control for fpga/programmer.cpp and utils/ (fpga_*, flac_stream_prefix.h, ae350_play.*), and its README: 'a fork of nand2mario's firmware-bl616'"
    - "nand2mario/tangcore README.md: the Apache-2.0 firmware licence"
    - "Tang-Phosphor, LICENSE and THIRD_PARTY.md: the model followed"
    - "Project statement recorded with the user, 2026-10-03: a preference for MIT unless Apache-2.0 turned out to be required"
  verification: "On 2026-10-06 every file under ports, tools, scripts and cmake was searched for Apache-2.0 and for nand2mario, TangCore and Tang-Control, and the authorship of each carried-over file was read from Tang-Control's history (core-log entry 38). Each THIRD_PARTY.md entry was written from a licence read directly. Revised 2026-10-11 (core-log entry 10): folded in THIRD_PARTY.md's coverage from the retired PROV-002 and the MIT trade-offs from the retired PROV-004."

- record_id: PROV-006
  kind: EXTERNAL
  topic_id: PROV
  title: "Amsterdam Tangram, the logo's typeface: 1001Fonts FFC licence, font never published"
  status: VERIFIED
  verified_date: 2026-11-22
  statement: "Amsterdam Tangram is a typeface by Nick Curtis, copyright (c) 2002 (the TTF's own copyright string: 'Copyright (c) 2002 Nick Curtis. All Rights Reserved'), one style, Regular, based on the lettering of the Dutch comic artist Joost Swarte. 1001Fonts distributes it under the 1001Fonts Free For Commercial Use License (FFC), whose text ships in the download as 1001fonts-amsterdamtangram-eula.txt. Section 2 permits free personal and commercial use, naming logos among commercial uses, provided the use is not racist or illegal; section 3 forbids modifying, altering, adapting or building upon the font without the author's written permission; section 4 permits conversion to webfont formats only unmodified; section 5 allows passing the original zip along for private use but forbids selling or publishing the font without the author's written permission; section 6 allows embedding in an application that does not distribute the font. The licence asks for no attribution."
  consequence: "The TinyTang logo's wordmark is set in this face, so the logo images may be published while the font may not: the TTF is never committed to this or any of the project's repositories, and aquasock.github.io does not load it as a webfont. The master logo SVG references the family by name, so it renders correctly only where the font is installed; tools/make_brand_pngs.py refuses to run otherwise rather than let Inkscape substitute a fallback face. The master names font-weight bold while the face has only Regular, so the rendered weight is whatever Inkscape synthesises, which is what the logo's author sees in Inkscape. Attribution is credited voluntarily in THIRD_PARTY.md, the site's footer and the site's README."
  sources:
    - "https://www.1001fonts.com/amsterdamtangram-font.html, read 2026-11-22: author Nick Curtis, licence 'Free for commercial use', 1001Fonts FFC"
    - "https://www.1001fonts.com/licenses/ffc.html, read 2026-11-22: the FFC licence, sections 1 to 7"
    - "amsterdamtangram.zip as downloaded by the user: 1001fonts-amsterdamtangram-eula.txt (2,457 bytes) and AmsterdamTangram.ttf (21,048 bytes, name table copyright string)"
  verification: "Confirmed 2026-11-22 (core-log entry 75) by reading the EULA shipped in the user's download against the licence page on 1001fonts.com, and the copyright string in the TTF's name table; the two licence texts agree. The installed copy at /usr/local/share/fonts/a/AmsterdamTangram.ttf was found by fc-list and is the one Inkscape renders with."

- record_id: PSX-001
  kind: DEVICE
  topic_id: PSX
  title: "This board's FPGA is revision C, while the core image it runs is revision B"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Sipeed identifies the device revision from the fifth character of the second marking line on the package. The installed part is marked GW5AST-LV138PG484AC1/I0, 2518CA0N, TS0E44.00, so it is revision C, and Gowin targets it as GW5AST-138C. The core image this project loads, nand2mario's console138k artifact, is built for revision B (DEV-002)."
  consequence: "A revision-B bitstream is what actually runs here and it works: the cartridge boots and the UART link answers. Worth knowing rather than assuming, because revision is what Gowin keys IP generation on and Tang-PSX regenerated all of its IP for revision C. Nothing in this firmware builds gateware, so the choice belongs to whoever builds the core images; this record exists so that a core which fails to configure is not blamed on the loader first."
  sources:
    - "Tang-PSX, .ai/core-reference.md record DEV-001, harvested as that project is archived"
    - "Sipeed wiki, How to Identify Device Version, as cited by TangMega-138K-example ddr_memory/README.md, commit 06e7d8b118d345915ab6f257b7c22226f81575cd"
  verification: "Read from Tang-PSX's reference, which verified it from a user photograph of the package on 2026-09-28. Not re-measured here; this project's own evidence is indirect, that a revision-B console138k image configures and runs on this board."

- record_id: PSX-002
  kind: DEVICE
  topic_id: PSX
  title: "GW5AST-138 logic and block-RAM resources"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "The device provides 138,240 LUTs, 139,095 registers and 340 BSRAM blocks. Each block is 18 Kbit, about 765 KB in total."
  consequence: "This project builds no gateware, so the figures bound only what can be asked of the cores it loads: on-chip block RAM cannot hold a PSX-class machine's working set, which is why the cores on this card depend on DDR3 or the dock's SDRAM rather than on BSRAM."
  sources:
    - "Tang-PSX, .ai/core-reference.md record DEV-002, harvested as that project is archived"
    - "Gowin EDA 1.9.11.03 place-and-route resource report for GW5AST-LV138PG484AC1/I0"
  verification: "Read from Tang-PSX's reference, which took it from Gowin's device totals. Not re-read from a datasheet here."

- record_id: PSX-003
  kind: BOARD
  topic_id: PSX
  title: "The FPGA end of the core UART link, and the board's 50 MHz clock"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "A 50 MHz oscillator drives FPGA pin V22 at LVCMOS33. The BL616 control UART reaches the FPGA on V14 (FPGA receive) and U15 (FPGA transmit), also LVCMOS33."
  consequence: "This is the far end of the link PROT-003 describes from the BL616 side, TX GPIO 28 and RX GPIO 27 at 2 Mbaud. When the link goes silent either end can be at fault, and these are the pins to probe on the FPGA side; the 50 MHz clock is the reference the Tang-Control-derived transports time themselves against."
  sources:
    - "Tang-PSX, .ai/core-reference.md record BRD-003, harvested as that project is archived"
    - "litex-boards commit e4307929c38a, litex_boards/platforms/sipeed_tang_console.py (clk50, serial)"
    - "Sipeed TangMega-138K-example commit 06e7d8b, ddr3_1v4_hs.cst (clk, uart_tx, uart_rx)"
  verification: "Read from Tang-PSX's reference. Not probed here; this project's evidence is indirect, in that its own transport over these pins works."

- record_id: PSX-004
  kind: BOARD
  topic_id: PSX
  title: "The module's 8-pin JTAG and UART header, U1201"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "The Tang Mega 138K module's 8-pin JST SH connector U1201 carries, by pin: 1 5V0 through diode D13, 2 TMS (T13), 3 TDO (U13), 4 TCK (V12), 5 TDI (R13), 6 RX into the FPGA (V14), 7 TX out of the FPGA (U15), 8 GND. On these docks the same JTAG nets run straight to the BL616 debugger, with a 0-ohm resistor on TDO. Pin 1 measures about 4.4 V."
  consequence: "Three rules follow, and together they explain the debugging arrangements this project inherited. An external JTAG adapter shares TCK, TMS and TDI with the BL616, which drives them while it loads a core, so the adapter must be released or unplugged during a tangload. Pins 6 and 7 must stay unconnected, because they are the core UART link. Pin 1 must not reach a 3.3 V adapter. It is also the configuration JTAG, not the AE350's debug JTAG. A Raspberry Pi Pico 2 running lonehog/JTAGprobe under OpenOCD found the TAP (IDCODE 0x0001081B) where openFPGALoader 0.13.1 did not, because its cmsisdap driver needs CMSIS-DAP v1 HID and the probe speaks v2."
  sources:
    - "Tang-PSX, .ai/core-reference.md record BRD-006, harvested as that project is archived"
    - "Sipeed tang_mega_138k_30353_Schematics.pdf, sheet JTAG Connector, U1201"
  verification: "Read from Tang-PSX's reference, where it was confirmed by unloaded voltage readings on the connector and by a working OpenOCD connection. Not re-measured here."

- record_id: PSX-005
  kind: BOARD
  topic_id: PSX
  title: "The dock's SDRAM add-on, and which memory belongs to whom"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "The dock exposes two 40-pin SDRAM connectors, J9 and J10, each able to carry one 16-bit SDR SDRAM; the add-on module is a Winbond W9825G6KH-6, 256 Mbit (32 MB) x16, 166 MHz grade, 3.3 V I/O, with CLK on connector pin 20. Separately the SOM fits two Hynix H5TQ4G63EFR-RDC x16 DDR3 devices forming a 1 GiB x32 array on a shared address and command bus."
  consequence: "Recorded because the memory question keeps coming up: the RAMs on this bench are distinct and only one belongs to the firmware. The BL616 has 320 KB of on-chip OCRAM and no external RAM (BL6-002); the FPGA has the DDR3 array and optionally these SDRAM modules on the dock. Nothing in this firmware touches either FPGA-side memory."
  sources:
    - "Tang-PSX, .ai/core-reference.md records SDR-001 and BRD-001, harvested as that project is archived"
    - "litex-boards commit e4307929c38a, sipeed_tang_console.py: sdram0/1_connector and the W9825G6KH6 module selection"
  verification: "Read from Tang-PSX's reference, which confirmed the part by photograph only. Which connectors are populated on this bench, and the connector pin mapping, are not verified."

- record_id: PSX-006
  kind: EXTERNAL
  topic_id: PSX
  title: "Reading a loaded core's state, and the core ID's low byte"
  status: SOURCED
  verified_date: 2026-10-03
  statement: "Tang-PSX's measurements of the Tang-Control transport: with a core loaded and answering, the status line reported active_core 81 (0x51) together with core_running: no, and at the main menu active_core was 0. So the reliable indicator of a loaded core is active_core, and it holds the low byte of the core's own CORE_ID, because the legacy core-ID response carries only that byte. Uploads were refused while a core was running, and cores are looked for at cores/<board>/ then cores/, with console138k as the board name. The link runs at 2,000,000 baud with a 5,000,000 fast mode, and the iosys clock must be at least eight times the baud rate."
  consequence: "Two things worth carrying. The low byte explains every core ID seen on this card - 0x01 nestang, 0x50 Phosphor, 0x51 Gate 1 - and it is exactly what this project's fpga probe reads back. And the eight-times rule is a precondition on the core, not on the loader, so it belongs to whoever builds a core image rather than to this firmware. Tang-PSX's TCTL records and this project's EXTCTL and TCTL records already cover the protocol and the search path; this record adds the state reading and the id byte."
  sources:
    - "Tang-PSX, .ai/core-reference.md records TCTL-001, TCTL-002 and TCTL-003, harvested as that project is archived"
    - "Tang-Control commit 26e975bef22b: utils/fpga_debug.h and scripts/tangctl.py"
  verification: "Read from Tang-PSX's reference, where the status lines were observed repeatedly while a core answered. This project's own fpga probe returning core 1 for nestang is consistent with the low-byte rule, but is not a measurement of the byte."

- record_id: BLE-001
  kind: BOARD
  topic_id: BLE
  title: "The Bluetooth antenna is a U.FL jack with nothing fitted from the factory; an external antenna is now on it"
  status: VERIFIED
  verified_date: 2026-10-10
  statement: "The BL616 on the dock is U9, BL616C-50-Q2I-QFN40. Its antenna pin, net BL616_ANT, runs through L9 (0 ohm) to U35, an IPEX U.FL Gen1 jack; C186 and C187 on that net are not fitted, and the board carries no antenna of its own. The jack is on the dock's underside, marked ANT, to the left of the upper USB-A port beside the RETRO READY logo. With nothing on it the radio received a phone and a Logitech K950 at arm's length, the K950 at -76 to -94 dBm, and connected to the K950, but some connection attempts ended with HCI status 0x3E (connection failed to be established), each cleared by trying again; the Xbox Wireless Controller read about -70 dBm held against the board and -83 dBm further away, and its connections failed repeatedly with 0x3E. On 2026-10-10 a 2.4 GHz 6 dBi antenna was fitted to U35 through a U.FL/IPEX to RP-SMA pigtail, and the same controller then read -33 dBm, with the 0x3E failures and wedged connection attempts gone."
  consequence: "This board's Bluetooth reliability depends on that antenna: a board without one works only close up, and the bare board's failures (0x3E at connect, failed first encryption) look like protocol problems while being signal. If the antenna is ever removed or the board replaced, expect those failures back before suspecting the firmware. A client must still treat 0x3E as retryable rather than as the device refusing. Seating the U.FL connector on the dock's underside is a blind job."
  sources:
    - "Sipeed Tang Mega NEO dock schematics 31004 and 31005, Rev 1.4, page 8 (USB-JTAG & UART): U9, BL616_ANT, L9, U35, C186, C187"
    - "Photographs of this board's underside supplied by the user, 2026-10-05, showing the fitted jack"
    - "This project's ports/bl616/tang_ble.c: blescan's RSSI table and the connection-failure reports"
  verification: "Bare jack observed on this board on 2026-10-05: blescan listed the user's phone and the K950 by name, and blekbd failed with 0x3E on several attempts and connected on a later one each time. Antenna fitted by the user and measured with blescan on 2026-10-10; the first pairing attempt afterwards encrypted, bonded and ran the whole setup (core-log entry 6). Revised 2026-10-11 (core-log entry 10): the record said nothing was fitted and no antenna had been tried."

- record_id: BLE-002
  kind: TOOLCHAIN
  topic_id: BLE
  title: "The SDK's Bluetooth build: which controller library, how it starts, and what it costs"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "The SDK selects the BL616's Bluetooth controller by CONFIG_BTBLECONTROLLER_LIB. ble1m10s1bredr0 is the all-roles build: central, peripheral, broadcaster and observer, 10 connections, no BR/EDR, and the one examples/btble/central uses. ble1m0s1bredr0 has no central and no observer role and one connection, and ble1m0s1sbredr1 adds BR/EDR but still has no central role. The stack is brought up in the order examples/btble/central uses: rfparam_init, btble_controller_init, hci_driver_init, then bt_enable, whose ready callback reports the result; there is no call to shut the controller down again. CONFIG_BT_SETTINGS defaults to 0, in which case the host keeps nothing in flash, so the host alone keeps pairing keys only until reset. Built into this firmware, against the same tree without Bluetooth, ble1m10s1bredr0 with CONFIG_RF 1 grows the image from 346,160 to 582,256 bytes (+236,096: the controller library 113,954, the host stack libblestack 69,615, libbl616_phyrf 35,744, librfparam 6,639, about 10 KB else), shrinks the linker's ram_memory region from 447 KB to 415 KB, adds 17.4 KB of .bss and 0.8 KB of ITCM, and cuts the heap available at boot (__HeapLimit - __HeapBase) from 192,196 to 139,588 bytes."
  consequence: "proj.conf sets CONFIG_BLUETOOTH 1, CONFIG_BTBLECONTROLLER_LIB ble1m10s1bredr0, CONFIG_RF 1 and CONFIG_BLE_USE_MAC2 0, because scanning and connecting need the observer and central roles. ports/bl616/tang_ble.c starts the stack on the first Bluetooth command, or quietly after the boot script when pairings are saved on the card (BLE-012), so a board that never uses Bluetooth runs as before; once started it stays up until reset. The image no longer fitted the old 0x80000 slot, which is why the slot grew (FLS-002). Pairings survive a reset through the card, not CONFIG_BT_SETTINGS (BLE-012), and the heap the running stack takes is BLE-014."
  sources:
    - "Bouffalo SDK 7f44f9e (2025-04-27), components/wireless/bluetooth/ble_common.cmake: the role settings for each CONFIG_BTBLECONTROLLER_LIB value"
    - "Bouffalo SDK 7f44f9e, examples/btble/central/proj.conf and its main: the library choice and bring-up order"
    - "Bouffalo SDK 7f44f9e, components/wireless/bluetooth/btblecontroller/lib: libbtblecontroller_bl616_ble1m10s1bredr0.a, ble1m0s1bredr0.a and ble1m0s1sbredr1.a"
    - "This project's proj.conf and ports/bl616/tang_ble.c: ble_start()"
    - "Linker maps of this firmware at cb9e7d4 with and without the Bluetooth block, compared on 2026-10-05"
  verification: "Both builds were made from the same tree on 2026-10-05 and their maps and images compared; the Bluetooth build ran blescan and blekbd on this board. Revised 2026-10-11 (core-log entry 10): the consequence still described start-on-first-command only, keys in RAM only and the heap as unmeasured, all overtaken by BLE-012 and BLE-014. Revised 2026-11-18 (core-log entry 51): Bouffalo SDK 2.3.36 ships libbtblecontroller_bl616_ble1m2s1bredr1.a, all LE roles with central and observer but 2 LE connections, plus BR/EDR; its library text is 359,013 bytes against 141,240 for ble1m10s1bredr0, and no BR/EDR-only BL616 library exists. Selected on the make command line (CONFIG_BTBLECONTROLLER_LIB=ble1m2s1bredr1 CONFIG_BT_BREDR=y, which override defconfig; proj.conf is not what the config generator reads), it makes a 1,074,784-byte TinyTang image against 803,632, and the heap at boot falls from 106,056 to 76,552 bytes, 42,828 free before the radio starts (BLE-020). Revised 2026-11-18 (core-log entry 57): defconfig now selects ble1m2s1bredr1 with CONFIG_BT_BREDR=y and CONFIG_BT_A2DP and CONFIG_BT_AVRCP off, so the ordinary build is the Classic one (BLE-023); the LE-only build is CONFIG_BTBLECONTROLLER_LIB=ble1m10s1bredr0 CONFIG_BT_BREDR=n on the make command line."

- record_id: BLE-003
  kind: TOOLCHAIN
  topic_id: BLE
  title: "UUID-filtered GATT discovery found nothing against a real keyboard"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "Against the Logitech K950, bt_gatt_discover with BT_GATT_DISCOVER_PRIMARY and the HID service UUID 0x1812 as the filter returned no attribute, though the device has that service; the same call with no UUID returned all seven of its primary services, the HID service among them at handles 0x001F-0x004D. Descriptor discovery filtered on the CCC UUID 0x2902 likewise returned nothing, while unfiltered descriptor discovery over the HID range returned every CCC. The cause in the SDK's host was not established."
  consequence: "ports/bl616/tang_ble.c discovers every primary service and every descriptor in range and filters on the UUID in its own callback, assigning each CCC to the characteristic with the highest value handle below it. Expect the same of any other HID device until a filtered discovery is shown to work."
  sources:
    - "Bouffalo SDK 7f44f9e, components/wireless/bluetooth/blestack/src/include/bluetooth/gatt.h: struct bt_gatt_discover_params"
    - "This project's ports/bl616/tang_ble.c: the discovery callbacks"
  verification: "Observed on this board on 2026-10-05 in consecutive blekbd builds against the same K950: the filtered forms ended discovery with nothing found, and the unfiltered forms found the service and the CCCs."

- record_id: BLE-004
  kind: TOOLCHAIN
  topic_id: BLE
  title: "A subscription's notify callback is called with NULL data when its CCC write succeeds"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "The SDK's blestack is built with BFLB_BLE_PATCH_NOTIFY_WRITE_CCC_RSP, which adds a final branch to gatt_write_ccc_rsp: when a write enabling notifications succeeds, it calls the subscription's notify callback with data NULL and length 0. The unpatched branches remain: a failed write removes the subscription, and a successful write of 0 (an unsubscribe) also calls the callback with NULL. The SDK's own gatt.h documents the callback's data parameter as 'If NULL then subscription was removed', so the patch gives NULL a second meaning the header does not mention."
  consequence: "A NULL report in the notify callback cannot be read as an unsubscribe: tang_ble.c logs it and keeps the subscription, after its first version cleared the value handle on it and so stopped matching every report that followed. The real confirmation is reading the CCC back, which returned 01 00 for each of the K950's subscriptions."
  sources:
    - "Bouffalo SDK 7f44f9e, components/wireless/bluetooth/blestack/src/port/include/config.h: BFLB_BLE_PATCH_NOTIFY_WRITE_CCC_RSP"
    - "Bouffalo SDK 7f44f9e, components/wireless/bluetooth/blestack/src/host/gatt.c: gatt_write_ccc_rsp()"
    - "Bouffalo SDK 7f44f9e, components/wireless/bluetooth/blestack/src/include/bluetooth/gatt.h: bt_gatt_notify_func_t's data parameter"
  verification: "Observed on this board on 2026-10-05: each of the K950's seven CCC writes produced a NULL callback, and the reports arrived once the code stopped treating it as an unsubscribe."

- record_id: BLE-005
  kind: TOOLCHAIN
  topic_id: BLE
  title: "Too many ATT requests issued at once from host callbacks deadlock the host"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "Issuing about fifteen ATT operations (subscribes, writes and reads) back to back from inside a host callback left the host stopped for good: the requests beyond the stack's few ATT TX buffers wait for a buffer, and the buffers are released by the same host context that is waiting, so none is ever freed. Issuing one operation at a time, each from the completion callback of the one before, completed the whole set."
  consequence: "ports/bl616/tang_ble.c queues the setup of a device (the pre-subscription reads, every subscription, the read-backs, then Exit Suspend) in hid_setup_reports() and runs it through hid_setup_next(), one operation in flight at a time, each started from the previous one's completion. Any further GATT client work must go through the same sequencer."
  sources:
    - "This project's ports/bl616/tang_ble.c: hid_setup_reports() and hid_setup_next()"
  verification: "Observed on this board on 2026-10-05: the build that issued everything at once stalled in the discovering state with no further callbacks, and the sequenced build completed setup and reached ready on the next run. Revised 2026-10-11 (core-log entry 10): the consequence named kbd_setup_reports(), kbd_setup_next() and kbd_setup_step_done(), since renamed when the keyboard code became the generic HID slot."

- record_id: BLE-006
  kind: EXTERNAL
  topic_id: BLE
  title: "Logitech K950 over Bluetooth LE"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "The Logitech K950 keyboard (the keyboard of the MK955 Signature Slim set), in Bluetooth mode rather than on its Bolt receiver, is a HID over GATT device on Bluetooth LE advertising as 'Logi K950'. It uses a random address that increases by one each time it is put into pairing mode by holding an Easy-Switch key (seen as DB:88:A7:81:D9:CF to D9:D4). It accepts Just Works pairing at security level 2. Its primary services are 0x1800, 0x1801, 0x180A, 0x180F (battery), the HID service 0x1812 at 0x001F-0x004D, Logitech's 0xFD72 and a 128-bit vendor service from 0x005B. In the HID service, HID Information is at value handle 0x21, Boot Keyboard Input at 0x23 (notify, CCC 0x24), Boot Keyboard Output at 0x26, the Report Map at 0x28, Reports at 0x2A, 0x2E, 0x31, 0x34, 0x38, 0x3C, 0x40, 0x44 and 0x48 (notifying at 0x2A, 0x34, 0x38, 0x3C, 0x40 and 0x44), the Control Point at 0x4B and Protocol Mode at 0x4D. Writing 0 to Protocol Mode puts it in boot protocol, which reads back as 00, and it then sends the standard 8-byte boot report: modifiers, a reserved byte and six keycodes."
  consequence: "The boot report is byte-for-byte the format the wired keyboard link carried, so the translation in tang_key.c applied to it unchanged; since core-log entry 25 retired the link it is the only keyboard input. Because the address changes with every pairing, a new pairing needs the device found in pairing mode; once paired, the bond on the card brings it back after a reset without that step (BLE-012). In boot protocol it still sent one 19-byte notification on 0x0044 beginning FF 04 00 01 01 01, presumably Logitech's own report, which a client should ignore."
  sources:
    - "Logitech MK955 Signature Slim product specifications: Bluetooth Low Energy connection beside the Logi Bolt receiver"
    - "GATT discovery and read-backs of this K950 by this project's ports/bl616/tang_ble.c (blekbd), 2026-10-05"
    - "Bluetooth SIG HID over GATT Profile 1.0: Protocol Mode, Boot Keyboard Input Report"
  verification: "On this board on 2026-10-05 blekbd paired with the K950, set boot protocol, wrote all seven CCCs and read them back as 01 00, and decoded 404 boot reports while the user typed: letters, Space, Enter, punctuation, right Shift, right Ctrl and right Alt, up to four keys held at once and every release. The user confirmed the result. Arrows, Esc and the function keys were not typed. Revised 2026-10-11 (core-log entry 10): the consequence said pairings are not kept across a reset, which BLE-012 changed."

- record_id: BLE-007
  kind: TOOLCHAIN
  topic_id: BLE
  title: "Only Bluetooth LE HID devices can be used; Classic HID has no host in the SDK"
  status: SOURCED
  verified_date: 2026-10-05
  statement: "The SDK's Bluetooth Classic support is a BR/EDR controller library, libbtblecontroller_bl616_ble1m0s1sbredr1, and the btprofile library, whose headers are a2dp, a2dp-codec, avdtp, avctp, avrcp, hfp_hf, rfcomm and sdp. There is no HID profile, host or device. The Rii K06 was recorded here as Bluetooth 3.0 and therefore Classic only, on the strength of its product listing; the unit used on this board also advertises HID over GATT on Bluetooth LE, pairs and reports (BLE-019)."
  consequence: "The board can use keyboards, mice and controllers that implement HID over GATT on Bluetooth LE, and nothing that speaks only Classic Bluetooth HID. A Classic HID host would have to be written on L2CAP over the BR/EDR library, and that library has no central role and is a separate build choice from the one this firmware needs (BLE-002). What decides usability is whether the device advertises over LE, not its product class or its listing: a device sold as Classic can still have an LE mode, and the K06 did."
  sources:
    - "Bouffalo SDK 7f44f9e, components/wireless/bluetooth/btprofile/include/bluetooth: the profile headers listed"
    - "Bouffalo SDK 7f44f9e, components/wireless/bluetooth/ble_common.cmake: ble1m0s1sbredr1 with CONFIG_BT_BREDR 1 and CONFIG_BT_CENTRAL 0"
    - "Amazon product listing for the Rii K06 supplied by the user as a PDF, 2026-10-05: the Bluetooth 3.0 claim this record took as Classic-only"
    - "This board, 2026-10-20: the same K06 advertising over LE and pairing as `blecombo` (BLE-019, core-log entry 5)"
  verification: "The SDK tree was read on 2026-10-05. No Classic device has been tried on this board. Revised 2026-10-20 (core-log entry 5): the K06 example was wrong -- the unit on this board advertises and pairs over LE with HID over GATT -- while the finding about the SDK's Classic profiles stands. Revised 2026-11-18 (core-log entry 51): with the LE + BR/EDR controller library the BL616 does run Classic inquiry and found an 8BitDo pad in Switch mode (BLE-020); the SDK still has no Classic HID host profile, so connecting a Classic gamepad remains to be written."

- record_id: BLE-008
  kind: EXTERNAL
  topic_id: BLE
  title: "A BLE keyboard has no heartbeat and bypasses the core"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "The K950 in boot protocol sends a boot report when its key state changes and nothing while a key is held: across 571 reports in a 60-second watch there was no periodic report. The report arrives at the BL616 over the radio and never passes through the FPGA core."
  consequence: "tang_key.c stops auto-repeat 300 ms after the last report (TANG_KEY_REPORT_TIMEOUT_MS), a rule first built on the retired wired link's 100 ms heartbeat from the core, so a BLE report must not be judged by it: tang_ble_keyboard() in ports/bl616/tang_ble.c reports the source live while the connection is READY, and the link's supervision timeout is the liveness signal, with the report zeroed on disconnect so a key held when the link drops is released rather than repeated. Because the core never sees the report, the left-alt pointer mode the wired link's core applied (nestang patch 0006) is applied in firmware by tang_key_pointer() in ports/bl616/tang_key.c (arrows to the D-pad, Enter to A, Esc to B, all withheld from typing), and tang_osd_desk.c ORs the result into the pad word; since core-log entry 25, which retired the wired link, it is the only keyboard."
  sources:
    - "blekbd watch of the K950 on this board, 2026-10-05"
    - "This project's ports/bl616/tang_key.h, TANG_KEY_REPORT_TIMEOUT_MS; third_party/patches/0006-pointer-mode.patch, link_key_to_pad"
  verification: "Host tests tools/tests/test_osd_desk.sh and test_key.sh cover repeat past 300 ms while live, release on disconnect, and pointer mode in console and desktop, and fail when the live flag or tang_key_pointer() is removed. The user confirmed on hardware on 2026-10-05 typing, repeat, release on power-off mid-hold, left-alt pointer and clicks and F12 (core-log entry 31)."

- record_id: BLE-009
  kind: EXTERNAL
  topic_id: BLE
  title: "Logitech M750 mouse over Bluetooth LE"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "The Logitech M750 mouse in Bluetooth mode is a HID over GATT device on Bluetooth LE advertising as 'Logi M750'. Like the K950 it uses a random address that increases by one each time it is put into pairing mode (seen as D6:86:9C:53:2B:57 to 2B:5A) and accepts Just Works pairing at security level 2. Its HID service is 0x001F-0x0035: HID Information at value handle 0x21, Boot Mouse Input at 0x23 (notify, CCC 0x24), the Report Map at 0x26, Reports at 0x28 (notify, CCC 0x29), 0x2C (notify, CCC 0x2D) and 0x30, the Control Point at 0x33 and Protocol Mode at 0x35. In report protocol, which it starts in, the report on 0x28 is 7 bytes: buttons in bytes 0-1 (bit 0 left, bit 1 right), X and Y as 12-bit signed values packed in bytes 2-4 (X = b2 | (b3 & 0x0F) << 8, Y = b3 >> 4 | b4 << 4), the wheel in byte 5 and, by position, horizontal pan in byte 6. Writing 0 to Protocol Mode puts it in boot protocol, which reads back as 00, and its boot report is then 4 bytes: buttons, X and Y as signed bytes, and the wheel as a signed byte. Like the K950 it sends one 19-byte notification beginning FF 04 00 01 01 01 on its vendor report, 0x2C."
  consequence: "Boot protocol gives the mouse everything the desktop uses, the wheel included, without parsing the report map; tang_mouse_boot_add() in ports/bl616/tang_pad.c reads it. The 7-byte report-protocol layout was decoded from motion and is not taken from the report map, so it must not be relied on for other mice. Out of range of the bare U35 jack (BLE-001) the link drops with HCI 0x08, a supervision timeout, and a reconnect using the RAM bond once failed encryption (security level 1, error 8) and then HCI 0x3E, after which the mouse no longer reconnected until it was put back in pairing mode."
  sources:
    - "blemouse and blekbd discovery, read-backs and watches of this M750 by this project's ports/bl616/tang_ble.c, 2026-10-05"
    - "Bluetooth SIG HID over GATT Profile 1.0: Protocol Mode, Boot Mouse Input Report; USB HID 1.11 Appendix B.2, the boot mouse report"
  verification: "On this board on 2026-10-05 a report-protocol watch while the user moved the mouse right, left, down and up gave the 7-byte layout above, and a boot-protocol watch gave 268 four-byte reports with motion and the wheel in both directions. The user then confirmed motion, clicks, drag, middle button, wheel and release on dropout in the desktop (core-log entry 32)."

- record_id: BLE-010
  kind: TOOLCHAIN
  topic_id: BLE
  title: "Bonded subscriptions outlive the connection unless volatile"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "In the SDK's Bluetooth host, remove_subscriptions() in blestack/src/host/gatt.c removes a subscription on disconnect only if the peer is not bonded or the subscription's flags carry BT_GATT_SUBSCRIBE_FLAG_VOLATILE; otherwise the bt_gatt_subscribe_params stays linked in the host's subscriptions list and is re-sent when the peer reconnects. bt_gatt_subscribe() returns -EALREADY (-120 here) when the params struct passed is already in that list."
  consequence: "A client that re-subscribes on every connection from its own params structs must mark them volatile, or a reconnect from a bonded peer, or a new pairing of the same device, finds them still linked: re-initialising one rewrites a list node the host is using, and subscribing it fails with -EALREADY. hid_add_sub() in ports/bl616/tang_ble.c sets the flag. Bonds now persist across resets (BLE-012), so this applies to every reconnect, not only within one boot."
  sources:
    - "Bouffalo SDK 7f44f9e, components/wireless/bluetooth/blestack/src/host/gatt.c: remove_subscriptions(), bt_gatt_subscribe()"
    - "Bouffalo SDK 7f44f9e, components/wireless/bluetooth/blestack/src/include/bluetooth/gatt.h: BT_GATT_SUBSCRIBE_FLAG_VOLATILE"
  verification: "On 2026-10-05, without the flag, the M750's re-pairing after a dropout logged 'subscribe 0x002C failed (-120)', and its failed reconnect showed the host completing a CCC write nobody had issued. With the flag the next pairing subscribed all three inputs (core-log entry 32). Revised 2026-10-11 (core-log entry 10): the consequence said bonds were in RAM only, which BLE-012 changed."

- record_id: BLE-011
  kind: TOOLCHAIN
  topic_id: BLE
  title: "Reconnection in this SDK is the whitelist initiator only"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "blestack/src/port/include/config.h defines CONFIG_BT_WHITELIST 1 unless it is already defined. In host/conn.c bt_le_set_auto_conn() is compiled only under !CONFIG_BT_WHITELIST, and in host/hci_core.c so is the disconnect path that puts an auto-connect object back to scanning; a build that calls bt_le_set_auto_conn() fails to link. What remains is bt_le_whitelist_add(), _rem() and _clear(), and bt_conn_create_auto_le(), which starts the controller's initiator with the whitelist filter policy. It returns -EINVAL during an explicit scan (BT_DEV_EXPLICIT_SCAN), while another connection is being made or with an empty whitelist, and -EALREADY while it is already running (BT_DEV_AUTO_CONN). When it connects a device, enh_conn_complete() clears BT_DEV_AUTO_CONN, so it stops after one connection; bt_conn_create_auto_stop() cancels it; and bt_conn_create_le() returns NULL while it runs."
  consequence: "ports/bl616/tang_ble.c keeps the whitelist equal to the paired devices that are waiting and restarts the initiator after every connection, disconnection and scan (ble_reconnect_update), under a lock because the shell and the background task both call it. It stops the initiator before blescan, pair and an explicit connect, and retries a failed start every second. A reconnection arrives on a connection object the host made itself, which hid_by_conn() matches to its slot by address."
  sources:
    - "Bouffalo SDK 7f44f9e, components/wireless/bluetooth/blestack/src/port/include/config.h: CONFIG_BT_WHITELIST"
    - "Bouffalo SDK 7f44f9e, components/wireless/bluetooth/blestack/src/host/conn.c: bt_conn_create_auto_le(), bt_le_set_auto_conn(), bt_conn_create_le(); host/hci_core.c: enh_conn_complete(), hci_disconn_complete()"
  verification: "The first build of entry 33 failed to link on bt_le_set_auto_conn. With the whitelist initiator the K950 and M750 reconnected after a power cycle and after going out of range, and three off/on cycles of the M750 each reconnected (core-log entry 33)."

- record_id: BLE-012
  kind: TOOLCHAIN
  topic_id: BLE
  title: "Pairings are kept on the SD card, and what a failed re-encryption means"
  status: VERIFIED
  verified_date: 2026-10-10
  statement: "With CONFIG_BT_SETTINGS 0 the host keeps no keys across a reset (BLE-002), and its settings backend (host/settings.c) stores through easyflash, which needs a key-value partition this board's flash layout does not have (FLS-002). The host's key table is reachable instead: bt_keys_find_addr() after pairing_complete gives the device's entry, and bt_keys_get_addr() at boot makes one that can be filled with the saved LTK (legacy or LE Secure Connections), IRK, flags and key size, after which a connection encrypts with it without pairing. Both the K950 and the M750 accepted that. On a reconnect of those two, on the bare jack (BLE-001), the first encryption attempt often failed with security level 1, error 8 (UNSPECIFIED) and then a disconnect with HCI 0x3E, and a following attempt succeeded: seen on the M750, where the second try encrypted, and on the K950 after a power cycle, where the third did. A different failure has the same surface: when a device has forgotten its key, for example because it was put back into pairing mode, the board's stored key can never encrypt again. Then the security callback may report error 2 (PIN_OR_KEY_MISSING), or may not fire at all, the connection showing only 'connected; requesting encryption' followed by HCI 0x3E with no 'encrypted' line; on the Xbox Wireless Controller that repeated on every attempt until the key was dropped by hand."
  consequence: "tang_ble.c captures the entry on pairing_complete into a record per slot, and the background task writes /sd/root/ble/bonds.bin (format in ports/bl616/tang_ble_bonds.h: magic, version, two 80-byte records, CRC-32; a damaged file means no pairings), reads it after the boot script, starts the stack quietly, restores the keys and puts the devices on the reconnect whitelist (BLE-011). The keys are stored unencrypted, so whoever holds the card can impersonate the board to those devices. An error-8 failure goes back to waiting and the next connection retries it, so it needs no handling, and it must not be used to drop a key: error 8 also arrives on signal alone, and dropping on it threw away good pairings. hid_security_changed() drops the stored key on PIN_OR_KEY_MISSING only, through hid_drop_key(), leaving the slot armed so the next connection pairs afresh. The silent case, a connection that reaches 'requesting encryption' and dies without ever logging 'encrypted', is not handled, and only blekbd forget (or blemouse forget) clears it; the narrow trigger, if one is added, is that sequence on a bonded slot, not the HCI code alone, because 0x3E is also a signal failure."
  sources:
    - "Bouffalo SDK 7f44f9e, components/wireless/bluetooth/blestack/src/host/keys.h: struct bt_keys, bt_keys_find_addr(), bt_keys_get_addr(); host/settings.c: easyflash backend"
    - "This project's ports/bl616/tang_ble.c: hid_capture_bond(), hid_restore_keys(), hid_security_changed() and hid_drop_key(); ports/bl616/tang_ble_bonds.c"
  verification: "tools/tests/test_bonds.sh checks the file format (15 checks). On 2026-10-05 the user paired both Logitech devices once, power-cycled the board without pairing mode and woke them, and both reconnected; the user also saw one go out of range and come back (core-log entry 33). On 2026-10-11 the M750 reconnected from the card after a power cycle and encrypted on its first attempt with the antenna fitted (core-log entry 9). The stale-key forms were observed with the Xbox controller on 2026-10-10: six error-8 attempts and then error 2 (core-log entry 3), and four silent 'requesting encryption' then 0x3E attempts ended by blekbd forget (core-log entry 5). Revised 2026-10-11 (core-log entry 10): the record said a failed first encryption needs no special handling, without the stale-key case. Revised 2026-10-13 (core-log entry 47): the card's folders moved under the shell's home, /root (cores, scripts, music, ae350, ble and demos, with ROMs in /root/data/nes), and the firmware's paths followed; the paths above are the new ones."

- record_id: BLE-014
  kind: TOOLCHAIN
  topic_id: BLE
  title: "Heap taken by the running Bluetooth stack"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "This SDK builds FreeRTOS with heap_3, so heap use is read from its own allocator, kfree_size() and g_kmemheap.heapsize in components/mm/mem.h; the allocator keeps no lowest-ever counter, so a transient peak is not measured. Starting the Bluetooth stack takes about 15.8 KB of heap (84,120 B free before and 68,292 B after in firmware 1cea7b9-dirty.a296b3b, 82,364 and 66,536 in a later one), and a connection about 700 B; reconnects return free heap to the same figure, so they do not leak. With both devices connected, 64,704 B of the 124,768 B heap stayed free, with a 40,536 B largest block, before and after seven cartridge loads and a desktop session. An earlier reading of 41,764 B free after a desktop session was not the desktop: every tangload, including the boot script's, leaked 4 KB (BL6-009) until that was fixed."
  consequence: "Bluetooth with two devices leaves about 65 KB of heap and a 40 KB largest block for everything else. A request near that size, such as the 32 KB script stack TinyDesk Shell asks for, can still fail once the heap fragments, which is why worker stacks are capped (BL6-009). `ble` reports free heap and the largest block."
  sources:
    - "Bouffalo SDK 7f44f9e, components/mm/mem.h and mem.c: kfree_size(); components/os/freertos/CMakeLists.txt: heap_3.c"
    - "This project's ports/bl616/tang_heap.c tang_heap_info() and ports/bl616/tang_ble.c ble_start_ex() and cmd_ble()"
  verification: "Read from the board with `ble` on 2026-10-05 (core-log entry 33), and with `ble` and `crash` after the leak fix (core-log entry 35). On 2026-10-11 `ble` read 64,984 B free of 122,744 B with a 52,664 B largest block, with the M750 paired (core-log entry 9). Revised 2026-10-11 (core-log entry 10): folded in the allocator details and the first measurement from the retired BLE-013."

- record_id: BLE-015
  kind: EXTERNAL
  topic_id: BLE
  title: "Xbox Wireless Controller over Bluetooth LE: pairing mode, pairing parameters and GATT map"
  status: VERIFIED
  verified_date: 2026-10-11
  statement: "The Xbox Wireless Controller is a HID over GATT device on Bluetooth LE with a public address (this one 78:86:2E:BB:45:79, Microsoft), advertising appearance Gamepad (0x03C4) and the HID service UUID 0x1812; it does not answer a Classic BR/EDR inquiry. BlueZ reads its PnP ID as USB 045E:0B13, version 0x0509. Its light blinks fast in pairing mode and slowly when idle and not pairing; pairing mode lasts a few minutes. Its LL features include LE Encryption, Data Packet Length Extension and LL Privacy, and its Peripheral Preferred Connection Parameters (handle 0x0007) are interval 6-12 (7.5-15 ms), latency 0, supervision timeout 300 (3 s); its ATT MTU is 23. Its Pairing Response is IO capability NoInputNoOutput, Bonding, no MITM, Secure Connections, key size 16, wanting EncKey and IdKey from the initiator and offering EncKey and IdKey as responder: against a bonding request it returns the intersection with what the initiator offered, and against BlueZ's request it negotiated initiator EncKey only (which LE Secure Connections ignores, so the host sends no keys) and responder EncKey and IdKey, after which it sends Identity Information and Identity Address Information. Its HID service is at 0x0016-0x0023: HID Information value 0x0018, HID Control Point 0x001A, Report Map 0x001C (283 bytes), an input Report at 0x001E (notify and read, CCC 0x001F) and an output Report at 0x0022 (write only); 0x0003 is the GAP Device Name, 'Xbox Wireless Controller'. A 128-bit vendor service 00000001-5F60-4C4F-9C83-A7953298D40D sits at 0x0024-0x002A, with characteristics 00000002-... at value 0x0026 (read), 00000003-... at 0x0028 (read) and 00000004-... at 0x002A (write). The controller sends input notifications on 0x001E on its own: about every connection event from the start of a link, before any CCC write, and even on an unencrypted link after pairing failed; on an encrypted link with BlueZ the first arrived 45 ms after encryption. It sends no ATT requests of its own to the host."
  consequence: "The controller works as a plain LE HID device on a mainstream host: with BlueZ 5.85 it paired with LE Secure Connections Just Works, bonded, and delivered 701 sixteen-byte reports while the user pressed buttons, with no vendor-service access and no host-side GATT server involvement. Bluepad32's uni_hid_parser_xboxone.c likewise performs no vendor write. Subscribing is not what starts its reports, so a host that sees no reports after encryption is not failing to subscribe. Commands fired at it from this board mean something only while it blinks fast. Its behaviour on this board's host is BLE-017, and its input report is BLE-016."
  sources:
    - "btmon captures of this controller pairing with the user's desktop (Intel adapter, BlueZ 5.85), 2026-10-11: one failed pairing (no agent) and one successful one, ~/xbox-desktop.snoop and ~/xbox-desktop2.snoop"
    - "GATT discovery, reads and blescan of this controller by this project's ports/bl616/tang_ble.c, 2026-10-10"
    - "Bluepad32's Xbox One parser, uni_hid_parser_xboxone.c"
  verification: "Observed on this board on 2026-10-10 across several pairings (core-log entries 3, 4, 5, 6 and 8), and on the user's desktop under btmon on 2026-10-11 (core-log entry 11). The blink meanings were confirmed by the user after several runs had read them backwards (core-log entry 8). Revised 2026-10-11 (core-log entry 11): added the pairing parameters, preferred connection parameters, PnP ID and unsolicited reports from the btmon captures."

- record_id: BLE-016
  kind: EXTERNAL
  topic_id: BLE
  title: "Xbox Wireless Controller: its 16-byte input report, from its Report Map"
  status: VERIFIED
  verified_date: 2026-10-11
  statement: "The controller's 283-byte Report Map describes a Game Pad (usage page 0x01, usage 0x05). Input Report ID 1 arrives over GATT as a 16-byte notification on 0x001E, without the report ID: X, Y, Z and Rz as four 16-bit little-endian axes with a logical range of 0 to 65535 (bytes 0-7, centred near 0x8000); Brake and Accelerator as 10-bit fields with a logical range of 0 to 1023, each padded to 16 bits (bytes 8-11); one 4-bit Hat switch, logical 1 to 8 with a null state, padded to a byte (byte 12); fifteen 1-bit buttons padded to 16 bits (bytes 13-14); and one Consumer-page bit padded to a byte (byte 15). Report ID 3 is an output report on the PID usage page: four 8-bit motor-scale fields on 0 to 100 and three 8-bit fields on 0 to 255."
  consequence: "A 16-byte report fits one notification at the default ATT MTU of 23, so the MTU is not an obstacle to reports and nothing needs to negotiate one. The Report Map arrives 22 bytes at a time at that MTU and has to be read with offsets, because the SDK does not continue a long read (gatt.h: 'the caller will need to read the remaining data separately using the handle and offset'); hid_read_done() re-issues the read from the next offset whenever a chunk fills the MTU. No report from this controller has yet reached this board."
  sources:
    - "The controller's Report Map read from value handle 0x001C by this project's ports/bl616/tang_ble.c, 2026-10-10, in 12-byte offset-tagged chunks"
    - "btmon capture of the controller paired with BlueZ, 2026-10-11: 701 notifications on 0x001E, every one Data[16]"
    - "Bouffalo SDK 7f44f9e, components/wireless/bluetooth/blestack/src/include/bluetooth/gatt.h: bt_gatt_read() long-value note"
    - "USB HID Usage Tables: Generic Desktop Game Pad, Simulation Controls Brake and Accelerator, Physical Interface Device page"
  verification: "Decoded by hand from the full map on 2026-10-10 (core-log entry 4); BlueZ's input device built from the same map gave axes swinging the full range and buttons 0-14 (core-log entry 6); the 16-byte length and the axis bytes were read from live notifications under btmon on 2026-10-11 (core-log entry 11). Revised 2026-10-11 (core-log entry 11): the record said 17 bytes, which counted the report ID that GATT does not send, and omitted the padding after the hat and the buttons."

- record_id: BLE-017
  kind: EXTERNAL
  topic_id: BLE
  title: "Xbox Wireless Controller on this host: no report has ever arrived, and two ways the link ends"
  status: VERIFIED
  verified_date: 2026-11-20
  statement: "On this board the controller has never delivered an input report, in two failure forms. In the first, seen on the bare jack (BLE-001) before the antenna was fitted, a fresh pairing at least once ran the whole setup -- discovery, the subscription with CCC 0x001F reading back 01 00, the full Report Map, Exit Suspend written to the Control Point and accepted, ready -- and the controller then sent no notification with buttons held and ended the link with HCI 0x13 (remote user terminated); at other times it ended the link earlier. In the second, seen consistently after the antenna was fitted, it bonds with LE Secure Connections on a link created at interval 40 (50 ms), latency 0 and supervision timeout 400 (4 s), never asks for other connection parameters, and answers no ATT request once the security procedure completes: a read of 0x0003 sent before security returned 22 bytes and then 2, 'Xbox Wireless Controller', while the same read after it never came back, primary discovery found 0 services, and a later bt_gatt_read() returned -ENOTCONN (-128) because the host held the link to be gone. With nothing issued after encryption -- no discovery, no subscription, no bond save -- the link was reported alive at 1, 2, 3, 5 and 8 s, none of five probe reads was answered, and it ended 8750 to 8801 ms after bonding with HCI 0x08, a supervision timeout, placing the controller's last packet near 4.75 s. On the next connection the controller reports error 2 (PIN_OR_KEY_MISSING), so it did not keep the bond this board saved. Once a bond exists it answers an unencrypted read with ATT 0x05 (Insufficient Authentication). An ATT MTU exchange sent while security was in progress drew ATT 0x0E (Unlikely Error) and HCI 0x3E on four attempts out of four. The second form is unchanged with host privacy off (CONFIG_DISABLE_BT_HOST_PRIVACY), which stops this board offering its identity key: paired, encrypted at level 2, 0 services, HCI 0x08, then error 2, twice, on firmware bb64cbb-dirty.34f7c44. With LE legacy pairing as well (smp_set_auth(BT_SMP_AUTH_BONDING), firmware cb9c96c-dirty.1055ce0) a third form appeared, repeated over six pairings: the controller encrypts, bonds and answers discovery after encryption, all five primary services including HID at 0x0016-0x0023; it then asks for its preferred parameters, which this board grants (interval 12, 15 ms; latency 0; timeout 300, 3 s), and the link ends with HCI 0x08 about one supervision timeout later, the next connection getting error 2. BlueZ moves the same controller to the same 15 ms and 3 s on its own initiative, with LE Connection Update, and receives 676 further reports. The update is not the cause: the controller asks this board for interval 6-12, latency 0, timeout 300 shortly after pairing, through the host's le_param_req, and with the request refused (firmware 9235969-dirty.ac83602) the link stayed at 50 ms and still ended the same way, discovery stalling after one or two answers, over three pairings in one 45-second watch. Since legacy pairing, most first connection attempts from this board end in HCI 0x3E (connection failed to be established) at -24 to -33 dBm, the controller never answering the board's connection; BlueZ connected to it first time on every attempt. An HCI trace of this board (bletrace, firmware 68ca825-dirty.c2a36fd) shows both: in a 0x3E attempt the board's LE Create Connection matches BlueZ's (scan 60/60 ms, interval 30-50 ms, public addresses) apart from a 4 s supervision timeout against BlueZ's 420 ms, the controller reports the connection complete at 50 ms, and about six connection events later it gives up with 0x3E, so the controller never heard from the peer at the link layer; and in every encrypted session the controller's last data packet arrives about 0.15 s after it sends its Identity Address Information, just after pairing completes on both sides, with the link timing out about 8.7 to 9.7 s after connection. At that same moment, on receiving the controller's IRK, this board's host issues LE Add Device To Resolving List, LE Set Privacy Mode and LE Set Address Resolution Enable (bt_id_add() in host/hci_core.c, used whenever the controller reports a resolving list), which BlueZ never issues during its session with the controller."
  consequence: "This is an open defect. On a working host (BLE-015) the controller sends reports within 45 ms of encryption with nothing asked of it, so on this board it is silent, not merely unsubscribed; and since it answers ATT before encryption and nothing after, the fault lies in the encrypted link or in how the controller judges the pairing, not in GATT. Ruled out: signal (antenna fitted), connection parameters requested by the controller (none), the ATT MTU (BLE-016), the order of the GATT setup steps (setup never starts), the vendor service (BLE-015), legacy pairing as the mode in use (the bond is LE Secure Connections), this firmware's post-pairing work (the hands-off run issued none), and this board's identity-key distribution and private address (privacy off changed nothing). LE Secure Connections is involved but is not the whole fault: with legacy pairing the controller answers after encryption, so the silence from encryption onwards is specific to Secure Connections on this board, while the link still fails a few seconds after pairing whether its parameter request is granted or refused, so the update is ruled out too. An HCI trace on this board (`bletrace`, read with tools/ble_trace_to_btsnoop.py and btmon) now shows the failure point: the controller stops sending data as pairing completes, which is also when this board's host turns on address resolution in its controller for the controller's IRK; that reconfiguration is not the cause: with public-address devices kept out of the resolving list (firmware 750bb0a-dirty.2c19591) no resolving-list, privacy-mode or address-resolution command reached the controller, and the controller still went silent at the same point in four encrypted sessions. An ATT MTU exchange sent once encryption is up, BlueZ's first operation (firmware 2a3e59b-dirty.e957079), is answered (MTU 23) and changes nothing either. In every traced encrypted session the controller's last two data packets are a GATT answer and an L2CAP Connection Parameter Update Request, sent about 0.1 s after pairing completes; it never sent that request to BlueZ, which moved it to 15 ms on its own about 2 s in, so the controller treats this board's link differently before any GATT difference arises. Creating the link at BlueZ's 45 ms and 420 ms and asking for a 251-octet data length once connected (firmware ba80bbf-dirty.8977791) changed nothing: the controller still asked for new parameters and fell silent at the same point. The controller accepted every LE Set Data Length command, but no LE Data Length Change event ever arrived, where BlueZ's adapter reported 251 octets each way, so whether this board's controller completes the exchange with the controller is not known. With BlueZ's own pairing flags as well (Bonding, MITM, Secure Connections, CT2; firmware b6a8490-dirty.f783aa8) this board's host traffic matches BlueZ's packet for packet through the moment of failure: encryption, an MTU Exchange Request, the controller's Identity Information and Identity Address Information, and no keys from the host. BlueZ's request is answered within 90 ms and the reports start; this board's is acknowledged at the link layer and never answered, and the controller's link layer stays up about 4.8 s more. The fault is therefore below the HCI, in the BL616's binary controller (libbtblecontroller_bl616_ble1m10s1bredr0.a), consistent with the 0x3E connects and the unreported data length change. The SDK in use is nand2mario's fork at 7f44f9e (2025-04-27); upstream bouffalolab/bouffalo_sdk has released components/wireless/bluetooth/btblecontroller about twenty times since, up to version 2.3.36 on 2026-10-03, with release notes that do not say what changed. That library (2.3.36, 8a3df34, 1,856,570 bytes, sha256 cf8b688b694bb96225d736c412350ea3c737f7a872bb755bb37ef267a2e64e23, version string lib_version_btblecontroller_1.6.210) keeps the controller API and the onchip HCI packet layout of this fork's, apart from bt_onchiphci_hanlde_rx_acl renamed bt_onchiphci_handle_rx_acl and upstream's host glue sending every command with dest_id 0, and it links against this fork's host with a shim for those two; but the board then hangs, with USB gone and no crash record, as soon as the radio is started. Upstream has also changed the BL616 PHY library (drivers/soc/bl616/phyrf, three releases since) and the BL616 linker scripts that size the controller's exchange memory (__EM_SIZE), so the controller cannot be taken alone: using it means taking upstream's radio layer, controller, PHY, RF parameters, memory layout and host glue, together. Still different from BlueZ and untested: who starts the parameter update (the controller asks this board; BlueZ updated before it asked); the pairing request's IO capability and MITM flag (BlueZ: KeyboardDisplay, MITM, CT2; both still end in Just Works); the responder key distribution this board asks for; the link layer, where BlueZ's adapter extended the data length to 251 octets at connection and used a 45 ms interval with a 420 ms supervision timeout; and the BL616 controller's handling of LE Secure Connections encryption, which no other device here has been shown to use. Do not issue an ATT MTU exchange while security is in progress."
  sources:
    - "This project's ports/bl616/tang_ble.c console logs on 2026-10-10 and 2026-10-11: setup steps, connection info, the probe reads of 0x0003, the hands-off hold and the disconnect reasons"
    - "btmon capture of the controller pairing with BlueZ, 2026-10-11 (~/xbox-desktop2.snoop)"
    - "HCI trace of this board's host recorded by ports/bl616/tang_ble_trace.c, decoded with btmon, 2026-10-11"
    - "github.com/bouffalolab/bouffalo_sdk commit history for components/wireless/bluetooth/btblecontroller since 2025-04-27, read 2026-10-11"
    - "bouffalolab/bouffalo_sdk 8a3df34: btblecontroller/lib/libbtblecontroller_bl616_ble1m10s1bredr0.a, btble_inc/hci_onchip.h and btble_lib_api.h, blestack/src/bl_hci_wrapper/bl_hci_wrapper.c, BLUETOOTH-LIBS.md; commit history of drivers/soc/bl616/phyrf and bsp/board/bl616dk/bl616_ram.ld"
    - "Bouffalo SDK toolchain sys/errno.h (ENOTCONN 128) and components/wireless/bluetooth/blestack/src/host/gatt.c; host/smp.c ID_DIST, SEND_KEYS and RECV_KEYS"
    - "Bluepad32 CHANGELOG.md, 5.0.0-beta0: 'Disabled LE Secure Connections by default to improve compatibility with BLE controllers that fail key exchange.'"
    - "This project's ports/bl616/tang_fpga_link.h: FPGA_CMD_INPUT 0x16 and FPGA_CMD_KEYBOARD 0x17"
  verification: "Observed on this board on 2026-10-10: the first form in core-log entries 3 to 5, the second over the instrumented builds of entries 7 and 8, with the pre-security answer and the post-security silence each seen on the same build. The privacy-off test ran on 2026-10-11 (core-log entry 11). Revised 2026-10-11 (core-log entry 11): added the privacy-off result, the comparison with the working BlueZ capture, and the untested differences that remain. Revised 2026-10-11 (core-log entry 12): added the legacy-pairing result and the connection update as the point of failure. Revised 2026-10-11 (core-log entry 13): the parameter update ruled out by refusing it; the 0x3E connect failures added. Revised 2026-10-11 (core-log entry 14): added the HCI trace findings. Revised 2026-10-11 (core-log entry 15): address resolution ruled out. Revised 2026-10-11 (core-log entry 16): the MTU exchange ruled out; the parameter request as the controller's last act. Revised 2026-10-11 (core-log entry 17): BlueZ's connection parameters and data length request ruled out. Revised 2026-10-11 (core-log entry 18): host traffic now matches BlueZ's; the fault placed in the controller library; newer upstream libraries noted. Revised 2026-10-11 (core-log entry 19): the newer controller library tried alone and found to hang the board. Revised 2026-10-11 (core-log entries 28 and 31): closed as unsupported on this board.  The move to Bouffalo SDK 2.3.36, made for this pad's controller library, changed nothing -- the pad pairs, encrypts, bonds and then goes silent exactly as the forms above record -- so the fault is confirmed to be the BL616's binary controller library and not the host, the SDK version or anything this project changes; rfparam_init() is called exactly as the SDK's own examples call it, so the radio path is not misconfigured either.  Two further facts close the question of what a working pad would have bought: the BL616's core link now carries the commands that send input into a core -- `FPGA_CMD_INPUT 0x16`, the buttons and the mouse's dx, dy and wheel, since core-log entry 79, and `FPGA_CMD_KEYBOARD 0x17`, the Bluetooth keyboard's HID boot report, since entry 80 -- where core-log entry 29 had recorded that it carried none, so what stands between a pad and a running core is this record's own finding, the binary controller library, and not the link; and no other BLE-HID gamepad was available to test, so whether this host path handles gamepads at all is untested, while a BLE keyboard and mouse both pair and report (core-log entry 31). Revised 2026-10-16 (core-log entry 82): the sentence that said the core link carried no command to send input into a core was rewritten, since entry 79's `0x16` and entry 80's `0x17` gave it two, and a source line for them was added. Revised 2026-11-18 (core-log entry 51): retried on firmware a1ba0eb-dirty.131fec9 with the antenna fitted: two attempts ended in HCI 0x3E (connection failed to be established); the third bonded, read the 283-byte Report Map, subscribed (CCC read back 01 00), wrote Exit Suspend and reported ready, then delivered 0 reports while the operator pressed buttons and moved the sticks, and the controller ended the link with HCI 0x13 -- the first failure form above, unchanged. Revised 2026-11-18 (core-log entry 59): retried on the Classic build's controller library ble1m2s1bredr1 (BLE-002, BLE-023). The second failure form is gone: the pad pairs with LE Secure Connections (Pairing Request and Response identical to BlueZ's apart from the host's IO capability, NoInputNoOutput against KeyboardDisplay, both Just Works), encryption comes up, the pad sends its Identity Information and Identity Address, and it answers every ATT request afterwards -- MTU, discovery, the whole Report Map, the CCC write (0x001F reads back 01 00) and Exit Suspend -- so the slot reaches ready. It still sends no notification with buttons held, keeps blinking fast as in pairing mode, and later ends the link with 0x13. Under BlueZ (~/xbox-desktop2.snoop) the pad notifies on 0x001E 45 ms after its keys, before any subscription; board HCI traces (bletrace, tools/ble_trace_to_btsnoop.py) show no notification reaching HCI at all. Ruled out: a second LE initiator during the pairing (the Rii K06 reconnect; with it stopped the pairing took 1.9 s against BlueZ's 1.7 s, and nothing changed). Remaining differences are below or beside the host: BlueZ's extended connection creation, its Write Authenticated Payload Timeout after encryption, its IO capability, and the binary controller's link layer. Parked by the operator. Two host-side findings: after a forget or a failed LE link, `blekbd pair` reports 'could not start connection' until a reboot; and this library's preset allows two LE connections (CONFIG_CON=2), one of which a waiting reconnect holds. Revised 2026-11-20 (core-log entry 63): the first host-side finding is a connection object left disconnected with a reference, which bt_conn_create_le() refuses for that peer (BLE-025), caught once with the K06 and parked; the Xbox pairing that was still saved in the blekbd slot was deleted with `blekbd forget`."

- record_id: BLE-018
  kind: BLE
  topic_id: BLE
  title: "2.3.36's bt_conn_unref asserts on an over-release, where the fork was silent"
  status: VERIFIED
  verified_date: 2026-10-11
  statement: "In blestack 2.3.36, bt_conn_unref() ends with BT_ASSERT(old > 0): it disassembles to an atomic_dec, a branch and a call to bt_assert, so releasing a reference that is not held asserts.  The fork's bt_conn_unref (nand2mario/bouffalo_sdk 7f44f9e) is only atomic_dec and a debug print, so the same over-release was silent there.  A connection object from bt_conn_create_le() comes with a reference the caller owns only when it is newly created; with an object already present for the peer it returns that object without one (conn.c, the 'not ref if conn of this peer has existed' fix), and bt_conn_lookup_handle() and bt_conn_lookup_addr_le() each take one of their own."
  consequence: "A connection reference must be released only when it was taken.  This port released references the SDK's own disconnect teardown already drops -- in hid_disconnected() and in hid_connected()'s error path -- which on 2.3.36 asserted in recv_thread and reset the board on every Xbox controller attempt, hiding the pad's own defect behind a crash."
  sources:
    - "Bouffalo SDK 2.3.36 components/wireless/bluetooth/blestack/src/host/conn.c: bt_conn_unref(), bt_conn_create_le(), bt_conn_lookup_handle(), bt_conn_lookup_addr_le() and bt_conn_set_state()"
    - "nand2mario/bouffalo_sdk 7f44f9e, components/wireless/bluetooth/blestack/src/host/conn.c: bt_conn_unref() with no assert"
    - "core-log entries 28 and 30"
  verification: "Established on the board on 2026-10-11: the crash record's assert was resolved against the ELF to hci_disconn_complete's final bt_conn_unref, and a link-time wrap of bt_conn_ref and bt_conn_unref that read conn->ref (offset 72, from bt_conn_unref's own disassembly) showed two references and three releases; removing this port's two releases closed it, and two pairing attempts then ran the full churn with no reset."

- record_id: BLE-019
  kind: EXTERNAL
  topic_id: BLE
  title: "The Rii K06 over Bluetooth LE: its HID layout, and boot reports on report characteristics"
  status: VERIFIED
  verified_date: 2026-11-20
  statement: "The Rii K06 in its LE mode advertises as \"K06 BLE Keyboard\" with the keyboard appearance (0x03C1) at a random address, and exposes the HID service over handles 0x0011-0x0034: Protocol Mode 0x2A4E at value 0x0013, Boot Keyboard Input 0x2A22 at 0x0015 (CCC 0x0016), Boot Keyboard Output 0x2A32 at 0x0018, Report Input 0x2A4D at 0x001A, 0x001E, 0x0022, 0x0025 and 0x002C, Boot Mouse Input 0x2A33 at 0x0029 (CCC 0x002A), Report Map 0x2A4B at 0x0030, HID Information 0x2A4A at 0x0032 and HID Control Point 0x2A4C at 0x0034. Its report map declares report ID 1 a keyboard (modifier byte, reserved byte and six key bytes, 8 bytes), ID 2 a consumer control (16-bit usage), ID 6 a system control (three buttons plus padding, 1 byte) and ID 3 a mouse (three buttons plus padding, X, Y and wheel, 4 bytes). It accepts a write of 0 to Protocol Mode and reads back as boot protocol, but no report arrives on either boot input: the keyboard's boot report arrives on the report characteristic at 0x001E and the touchpad's on the one at 0x002C, each without a report-ID prefix."
  consequence: "A combo slot cannot rely on the boot input handles, because this device puts the boot formats on report characteristics. Boot protocol defines exactly two report formats and no others, so an 8-byte input is the keyboard boot report and a 3- or 4-byte input is the mouse boot report wherever in the HID service it arrives, and hid_notify() routes the combo slot by that rule (core-log entry 5). The consumer and system reports (2 and 1 bytes) are not decoded. The K06 takes a new random static address each time it pairs, the second byte rising by one (D1:0D, D1:0E, D1:0F, D1:10, D1:11, D1:12:38:F6:3A:FF over six pairings on 2026-11-20), so a pairing it has replaced elsewhere is not just refused but never seen again: the reconnect whitelist holds the old address, and the slot waits with the pad advertising nearby until it is forgotten and paired again."
  sources:
    - "This board, 2026-10-20: `blecombo pair` and two `blecombo watch` runs against the unit, logging the characteristic table, every Report Map chunk and the notifications themselves"
    - "core-log entry 5"
  verification: "Observed on the hardware on 2026-10-20 with the keyboard and touchpad both in use: 60 eight-byte keyboard reports on 0x001E and 188 four-byte mouse reports on 0x002C in one 18 s watch, and none on the subscribed boot inputs 0x0015 and 0x0029. The user then accepted keys at the console, the desktop pointer and its buttons, the console's wheel-and-click gesture, and typing into a desktop window. Revised 2026-11-20 (core-log entry 63): the combo slot, saved as D1:0D:38:F6:3A:FF, stayed waiting while `blescan` saw the pad advertising as D1:0E:38:F6:3A:FF, and each of the following five pairings with `blecombo pair K06` connected it at an address one higher in the second byte."

- record_id: BLE-020
  kind: TOOLCHAIN
  topic_id: BLE
  title: "With the LE + BR/EDR controller library the BL616 sees Classic gamepads; connecting them needs a Classic HID host that does not exist yet"
  status: VERIFIED
  verified_date: 2026-11-18
  statement: "Built with CONFIG_BTBLECONTROLLER_LIB=ble1m2s1bredr1 and CONFIG_BT_BREDR=y (BLE-002), TinyTang gains `btscan`, a Classic inquiry through the host's bt_br_discovery_start(), printing address, RSSI, Class of Device and the EIR name. On the board, with the operator's 8BitDo pad in pairing mode, a 12 s inquiry reported one device: E4:17:D8:17:4D:7F, -71 dBm, class 002508 (peripheral, gamepad), name 'Pro Controller' -- the pad in its Switch mode, under 8BitDo's address prefix. LE scans of the same pad in four of its modes, and of a Wii U Pro Controller, never showed it. Starting the radio drops the USB console for a few seconds, on this build as on the LE-only one, and it comes back. The SDK's Classic host has L2CAP, SDP, RFCOMM, A2DP, AVRCP, HFP and SPP but no HID host, so nothing connects to a gamepad yet."
  consequence: "Classic gamepads -- most controllers, and the 8BitDo and Wii U Pro pads in particular -- are reachable from this board's radio, which BLE-007 had left as impossible for want of a HID host. Writing that host (two L2CAP channels, PSM 0x11 and 0x13, pairing, and each family's setup, as Bluepad32 does) is the remaining work, and a raw-report connection test should come first. The cost is memory and room: the build is 1,074,784 bytes, which needed the larger application slot (FLS-002), the heap falls to 42,828 bytes free before the radio starts and the radio takes about 17 KB, and LE connections drop from 10 to 2; whether LE keyboards and mice still pair on it has not been tried. The ordinary build does not include any of this."
  sources:
    - "`ports/bl616/tang_ble.c` `cmd_btscan`, compiled only with CONFIG_BT_BREDR; Bouffalo SDK 2.3.36 components/wireless/bluetooth/blestack/src/include/bluetooth/bluetooth.h (bt_br_discovery_start, struct bt_br_discovery_result), ble_common.cmake and ble_common_readonly.cmake (the ble1m2s1bredr1 preset)"
    - "Records BLE-002, BLE-007, FLS-002"
  verification: "On the board on 2026-11-18 (core-log entry 51), firmware bef2658-dirty.aa1a253 built that way: platform, crash (no record), and the btscan result above with the operator's pad in pairing mode. Revised 2026-11-18 (core-log entry 52): with A2DP and AVRCP off and the RAM cleanup of BL6-012 the Classic build is 1,041,952 bytes and has 95,468 bytes of heap free with the radio up, and the desktop runs on it; the LE combo keyboard and touchpad (BLE-019) paired and reported on it. Revised 2026-11-18 (core-log entry 57): this is now the default build (defconfig), btscan moved to ports/bl616/tang_btpad.c, and the Classic HID host it lacked exists (BLE-023)."

- record_id: BLE-021
  kind: TOOLCHAIN
  topic_id: BLE
  title: "The 8BitDo connects over Classic L2CAP as a HID device, reports in the Switch Pro simple format, and reconnects by itself"
  status: VERIFIED
  verified_date: 2026-11-18
  statement: "On the Classic build (BLE-020) the test command `bthid` (ports/bl616/tang_ble.c, CONFIG_BT_BREDR only) connects a Classic HID device using only the SDK's L2CAP: bt_conn_create_br, then bt_l2cap_chan_connect to PSM 0x11 (control) and 0x13 (interrupt) with BT_SECURITY_L2, which makes the stack pair with Secure Simple Pairing; s_auth_cb has no passkey callbacks, so the IO capability is NoInputNoOutput and Just Works is confirmed by the stack, and the pad bonded. No SDP query was needed. Both channels opened with an outgoing MTU of 508. The 8BitDo in Switch mode then sent 13-byte input reports a1 3f b1 b2 hat lx ly rx ry, the sticks little-endian 16-bit with centre about 0x8000 (0x7ff0 or 0x8000) and range about 0x0000 to 0xfff0, continuously rather than only on change (4,177 reports of which 256 differed in one session). Pressed one at a time: b1 bits 0x01 B, 0x02 A, 0x04 Y, 0x08 X, 0x10 L, 0x20 R, 0x40 ZL, 0x80 ZR; b2 bits 0x01 minus, 0x02 plus, 0x04 left stick click, 0x08 right stick click, 0x10 home, 0x20 capture; hat 0x08 centred, 0x00 up, 0x02 right, 0x04 down, 0x06 left (odd values the diagonals, by the format, not pressed). Turned off, the link dropped with reason 0x08; woken, the pad paged the board (BR/EDR connectable, PSM servers for 0x11 and 0x13 registered), authenticated with the stored key and opened both channels itself, and reports resumed. Opening the host's channels at the same moment collided: the link went down with reason 0x24 (LMP response timeout) before security was up, so on a link the pad makes the host waits for the pad (3 s in bthid). Reference rule in this SDK: for a link the host initiated (BT_CONN_BR_INITIAL_MASTER) the reference bt_conn_create_br returns is the stack's and notify_disconnected drops it after the disconnected callbacks (BFLB_BREDR_PATCH_FIX_BREDR_CONN_REF_AFTER_ROLE_SWITCH); dropping it in the callback too underflowed bt_conn_unref, whose BT_ASSERT reset the board in recv_thread when the pad was turned off. A failed connect never reaches notify_disconnected, so there the caller drops it."
  consequence: "A Classic HID host for this pad needs no HID or SDP library: two L2CAP channels, the fixed 0x3F layout above, and the link key kept across reboots so the woken pad can reconnect. The driver must accept the pad's channels on reconnection rather than open its own, and must follow the reference rule above. The link key is not saved in this test, so after a reboot the pad must be paired again."
  sources:
    - "`ports/bl616/tang_ble.c` (bthid); Bouffalo SDK 2.3.36 blestack/src/host/conn.c (bt_conn_create_br, bt_conn_set_state, notify_disconnected), hci_core.c (conn_complete, hci_disconn_complete, io_capa_req), l2cap_br.c (bt_l2cap_br_chan_connect, l2cap_br_conn_security)"
    - "Records BLE-020 (the Classic build and btscan), BLE-002 (the controller libraries)"
  verification: "On the board on 2026-11-18 (core-log entry 54), Classic firmware d1230b1-dirty.7c661c0 and its two predecessors in the same cycle: `bthid E4:17:D8:17:4D:7F` with the pad in pairing mode, the operator pressing each control in turn, turning the pad off and waking it. Firmware d1230b1-dirty.cc50667 reset on the power-off with a FreeRTOS assert in recv_thread at the return address after handle_event in hci_event, traced through the tail calls of notify_disconnected, bt_conn_unref and bt_assert in the disassembly; d1230b1-dirty.55b33a2 survived it and showed the pad reconnecting and the 0x24 collision; d1230b1-dirty.7c661c0 showed the reconnection opening both channels and reports resuming. Revised 2026-11-18 (core-log entry 57): the bthid test command was replaced by the btpad host, which keeps these rules (BLE-023)."

- record_id: BLE-022
  kind: TOOLCHAIN
  topic_id: BLE
  title: "How the operator's Bluetooth pads, keyboards, mice and speaker pair and report, measured on a PC"
  status: VERIFIED
  verified_date: 2026-11-18
  statement: "Each device was paired with this workstation's BlueZ 5.85 by tools/bt_profile.py with a NoInputNoOutput agent, the IO capability the Tang has (BLE-021), and none asked for a passkey or reached the agent with a PIN request. Classic: the 8BitDo pad in Switch mode (057E:2009, driver nintendo) declares input 0x3F of 11 bytes (16 buttons, 4-bit hat, four 16-bit sticks), 0x21 and 0x30 of 48 bytes and 0x31 to 0x33 of 361, and outputs 0x01 and 0x10 to 0x12; the Wii U Pro Controller (name Nintendo RVL-CNT-01-UC) and a Wiimote with Motion Plus (RVL-CNT-01-TR) are both 057E:0330 under the wiimote driver, with only vendor reports (outputs 0x10 to 0x1A, inputs 0x20 to 0x22 and 0x30 to 0x37), so they speak the Wii Remote protocol and need a report mode and extension initialisation before they report; the nunchuck and the Classic Controller arrived as Wiimote extensions alongside Motion Plus. LE (HID over GATT): the Xbox Wireless Controller (045E:0B13, firmware 0x0509, driver microsoft) declares one 16-byte input report 0x01 (four 16-bit sticks, two 10-bit triggers, hat 1 to 8, 15 buttons, Share) and an 8-byte rumble output 0x03; the Logitech M750 L mouse (046D:B02C, hid-generic) reports 7 bytes in 0x02 with 12-bit relative X and Y; the Logitech K950 keyboard (046D:B386, hid-vivaldi) reports keys in a 7-byte 0x01 with no reserved byte and consumer keys in 0x05; both Logitech devices also carry HID++ in 0x11; the Rii K06 (04E8:7021, samsung) uses the 8-byte boot keyboard layout in 0x01 and a 4-byte boot-style mouse report with wheel in 0x03. The 8BitDo Cube 2 speaker (Classic, class 0x240414) offers A2DP sink, AVRCP and Hands-Free, and PipeWire lists SBC and SBC-XQ as its only A2DP codecs. BlueZ's LegacyPairing property was not consistent (the same Wiimote reported no once and yes twice), so whether the Wii devices pair with a legacy PIN is not established. Revised 2026-11-18 (core-log entry 56): a btmon capture of the Wii U Pro Controller pairing from its sync button settles it: after Authentication Requested and a negative Link Key Request reply the pad sent PIN Code Request, BlueZ's wiimote plugin answered with the 6-byte binary PIN 87 b7 c9 4e 47 c4, which is the host's address C4:47:4E:C9:B7:87 lowest byte first, and the pad issued a combination link key and encryption followed. The SDK's bt_conn_auth_pincode_entry() takes the PIN as a C string and measures it with strlen, so an address byte of 0x00 would cut such a PIN short."
  consequence: "The Classic HID host needs per-family handling rather than one decoder: the Switch Pro 0x3F report (done in bthid), and a Wii Remote handler for report mode and extensions, which also answers the legacy PIN request with the Tang's own address bytes, lowest first, as a 6-byte binary reply rather than through bt_conn_auth_pincode_entry(). On LE, the Logitech mouse and keyboard need the boot protocol or a descriptor decoder, since the Tang's LE code expects boot layouts; the K06 already fits them. The Xbox pad's report is plain HID, so its failure on this board (BLE-017) is not about its report format, and the Classic build's different controller library is worth one retry. The speaker needs only SBC, the codec the SDK's A2DP source provides."
  sources:
    - "`docs/bt-profiles/` (README.md and one JSON per device, with each raw report descriptor); `tools/bt_profile.py`; `tools/tests/test_bt_profile.sh`"
    - "Records BLE-017 (the Xbox pad on the LE-only build), BLE-021 (the 8BitDo on the Tang)"
  verification: "On 2026-11-18 (core-log entry 55) the operator put each device in pairing mode and pressed every control while bt_profile.py watched its input nodes; the descriptor decoder's report sizes match the bytes the Tang received from the 8BitDo (BLE-021), and test_bt_profile.sh checks them against five recorded descriptors. Revised 2026-11-19 (core-log entry 60): the Cube 2 speaker is reachable from the board, a Classic inquiry finding E4:17:D8:20:5F:C5 as class 240414 at -84 dBm, but nothing can connect to it yet: `btpad` refuses it because cod_is_pad() accepts only class 0x05 with minor 1 or 2, and no A2DP source exists in the port while defconfig leaves CONFIG_BT_A2DP off. The SDK does carry source calls -- bt_a2dp_send_media(), bt_a2dp_get_media_tx_mtu(), bt_a2dp_register_endpoint() and an SBC encoder behind a2dp-codec.h -- so a speaker is a feature to build, not a device to qualify."

- record_id: BLE-023
  kind: TOOLCHAIN
  topic_id: BLE
  title: "The Classic gamepad host: pairing, keys on the card, reconnection, and the controls on the console and desktop"
  status: VERIFIED
  verified_date: 2026-11-21
  statement: "ports/bl616/tang_btpad.c is the Classic HID host, built by default since defconfig selects ble1m2s1bredr1 (BLE-002). `btpad pair` runs a Classic inquiry, picks the strongest device whose Class of Device is a gamepad or joystick, clears any old key for it and links to it; opening the control channel (PSM 0x11) at security level 2 makes the stack pair with Just Works, then the interrupt channel (PSM 0x13) opens. Two pad slots; `btpad status`, `btpad watch`, `btpad <addr>` and `btpad forget` complete the command, and btscan lives beside it. The stack keeps BR/EDR link keys in RAM only here (its store needs CONFIG_BT_SETTINGS), so the key is copied into /sd/root/ble/br_keys.bin (magic TTBR, version 1, two 50-byte records with address, link key flags, key and name, CRC-32; tang_btpad_codec.c) and written back with bt_keys_get_link_key() each time the radio starts; the radio starts at boot when a pad is saved, page scan is on and the HID PSMs are registered as servers, so a woken pad pages the board, authenticates and opens both channels itself, and the host steps in only after 3 s (BLE-021). A Classic link from a device that is not a saved pad or a pairing in progress is disconnected. The controller reports Simple Pairing Complete before Link Key Notification, so in the pairing callback the key is not yet in the host's table: the first build saved nothing ('paired, but no key to keep'); the key is now taken when encryption is up or a channel opens. The pad's 0x3F report drives the desktop through the wired Wii Classic Controller's key map, tang_wii_apply with kind CLASSIC and a separate state per pad: A and B the pointer's buttons (a click runs the line at the prompt), X Escape, Y Tab, plus Enter, minus F10, the D-pad the arrow keys; R is not passed, so the D-pad never becomes the pointer as it does on the Classic. Home shows and hides the desktop as LB in the pad word, of which the desk layer takes only LB, and only as a tap (core-log entry 66): pressed and released with no other button pressed in between, then reported as LB for TANG_BTPAD_TAP_MS (260 ms), the rule TinyNES's desk_link.sv applies to the wired pad, so home held with another button is a game's chord; it is kept out of the Wii sample so it cannot toggle twice; L is a game's button. The game is given the pads through PROT-002's 0x09 (FPGA_CMD_JOYSTICK): tang_btpad_core_bits() puts every button by position into the SNES order of tang_pad.h (B, Y, SELECT from minus, START from plus, the directions from the hat or the left stick past the dead zone, A, X, L, R) with home in bit 12 as a level, and tang_osd_desk.c's joystick_frame() sends pad 1 as hid1 and pad 2 as hid2 every 40 ms poll while either holds a button and once when both are released, zeros while the overlay is shown, and never through a host's pipe; a word is remembered only once its frame is on the link. The left stick moves the pointer, dead zone 0x0C00 and at most 48 counts a poll, half the nunchuck's 96 after the operator found that too fast, or at the prompt walks the history as the wheel; the right stick is the desktop's wheel. A low stick Y value is up, as the HID convention says. For the Wii family (core-log entry 60): a PIN request is the only notice that a legacy pairing is under way, because the stack calls pairing_complete only from its SSP path while a PIN pairing ends at the AUTH_COMPLETE event, whose handler calls link_encr() alone, so tang_btpad_pincode() marks the key due itself and the existing capture points take it once encryption is up or a channel opens; a pad that paired by PIN is kept as TANG_BTPAD_KIND_WII, for which the host does not wait BTPAD_PAD_OPENS_MS but opens both channels as soon as the link is up, because a Wii pad opens none of its own. The desktop (core-log entry 61): ports/bl616/td_bluetooth_app.c shows five slots, Keyboard, Mouse and Combo from tang_ble.c through TinyDesk's unchanged td_bt_ops_t, and Pad 1 and Pad 2 from tang_btpad.c through the port's own tang_bt_pad_ops_t (ports/bl616/tang_bt_ops.h, ports/bl616/tang_bt_port.c) with the same contract: Pair... runs a 10 s inquiry offering only peripherals, a gamepad first as HID, then a pairing for that pad with a 40 s limit; Off and On set a per-pad off flag; Forget clears the slot. tang_btpad.c runs these as jobs on the ble task, which only steps them and never blocks, since the same task answers PINs and opens channels: one job at a time under the shared radio claim, released when the link is started; a pad already saved in the other slot is refused, a different saved pad in the target slot is replaced after its link drops (5 s at most). The off flag is byte 3 of a 50-byte br_keys.bin record, which older files hold as 0 and so read as on; a pad that is off is not counted for starting the radio at boot, its own reconnection is refused and disconnected, and `btpad on|off N` sets it from the shell. The LE-only build keeps the two pad rows with the reason they cannot work there and no buttons."
  consequence: "One Switch-mode pad pairs once with `btpad pair` and then works from power-up by pressing a button, at the console and on the desktop, alongside the wired pads and the LE keyboard and mouse. The cores receive the pads through 0x09 (core-log entry 66): TinyNES merges pad 1 into player 1 and pad 2 into player 2 with its wired Classics, and TinySNES ORs hid1 and hid2 into its joypads by design (iosys_bl616.v), though no SNES game has been played with a Bluetooth pad; the desktop core leaves hid1 unconnected and TinyPhosphor only shows it in a debug register. A Wii-family pad pairs once by legacy PIN and then reports, and output reports can be sent to it with `btpad send`, but it does not yet reconnect: a woken Wii U Pro pages the board, is handed the key it generated at pairing, and ends the link with Auth Complete 0x13 about 1 ms later, repeatedly and with no user input, which is the open blocker (core-log entry 60). Its 0x34 extension report is not decoded yet; that handler is step 2. The desktop's Bluetooth window pairs, turns off, turns on and forgets a pad slot without the shell (core-log entry 62). This pad's map is the standard for every pad on the desktop (core-log entry 64): its stick handling is ports/bl616/tang_pad_stick.c, which the wired Classic and nunchuck (WII-002, WII-003) share, and its buttons go through the same key map in tang_wii_apply."
  sources:
    - "`ports/bl616/tang_btpad.c`, `tang_btpad.h`, `tang_btpad_hooks.h`, `tang_btpad_codec.c`, `tang_btpad_codec.h`; `ports/bl616/tang_ble.c` (Classic dispatch, the worker task's BLE_EV_BTPAD, boot); `ports/bl616/tang_osd_desk.c` (desk_joypad, tang_btpad_poll, joystick_frame); `ports/bl616/tang_fpga_link.h` (FPGA_CMD_JOYSTICK); `ports/bl616/tang_pad.h` (the core word's bits); `ports/bl616/tang_wiipad.c` (tang_wii_apply); `defconfig`; `tools/tests/tb_btpad.c`, `tools/tests/tb_btpad_host.c` and `tools/tests/tb_osd_desk.c`; TinyNES `fpga/ae350_soc/desk_link.sv` and `firmware/apps/nes_bench/main.cpp` (read_pad, link_held); Bouffalo SDK 2.3.36 blestack/src/host/keys_br.c (the RAM-only key list without CONFIG_BT_SETTINGS) and hci_core.c (link_key_notify)"
    - "Records BLE-021 (the connection rules), BLE-022 (the device profiles), BLE-002 (the controller library)"
  verification: "On the board on 2026-11-18 (core-log entry 57) with firmware 3b72d27-dirty.3eec454 and its predecessors in the cycle: btpad pair paired the 8BitDo E4:17:D8:17:4D:7F and saved its key; after a relay power cycle the pairing loaded from the card and the woken pad reconnected and reported with no pairing mode; btpad watch showed A, B, home, the D-pad and the left stick in all four directions on the right pad-word bits; the operator selected desktop from the history with the D-pad, ran it with A, used the pointer, clicks and home, confirmed R no longer moves the pointer and passed the halved stick speed. Host tests: test_btpad.sh 87 checks, test_osd_desk.sh 136. Revised 2026-11-18 (core-log entry 59): for the Wii family the auth callbacks gained pincode_entry; tang_btpad.c answers a legacy PIN request from its background task with this board's public address, lowest byte first, through bt_conn_auth_pincode_entry() when no byte is 0x00 and otherwise as a raw HCI PIN Code Request Reply (0x040D) with length 6; a pad that paired by PIN is kept as TANG_BTPAD_KIND_WII; `btpad send N <hex>` sends output reports on a pad's interrupt channel. Host-tested (test_btpad_host.sh, 50 checks, both PIN paths failing under mutation) and installed as 964a437-dirty.e446a4c, not yet tried with a Wii pad Revised 2026-11-19 (core-log entry 60): tried with the Wii U Pro on firmware e6f223e-dirty.277a291, and three faults were found and fixed, none of them guessed at. The PIN reply was unreachable because bt_conn_auth_cb_register() refuses a table that sets pincode_entry with no cancel (BLE-024), so bt_auth stayed NULL and every PIN request was answered negatively; hid_auth_cancel now makes the table acceptable, the PIN was noted and answered with rc 0, and the pad paired with encryption up and both channels open. The key was then still not kept, because pairing_complete is fired only from the SSP path, so tang_btpad_pincode() now sets key_due: the key was saved, and after a relay power cycle the slot reloaded from the card as Nintendo RVL-CNT-01-UC of kind wii. The 3 s channel wait was wrong for a Wii pad, which opens none: eight connect-and-drop cycles with reason 0x13 in fifteen seconds with no channel ever opened, fixed by skipping the wait for TANG_BTPAD_KIND_WII. btpad watch was widened from a 16-byte cut to whole reports in 12-byte rows, because a 0x34 extension report is 23 bytes and its buttons are at the end. Hand-setup of the pad then proved the transport: player LED, both extension writes acknowledged as report 0x22 with error 0, the extension identity read returning report 0x21 containing a4 20 01 20, and report mode 0x34 streaming extension data. The reconnection remains open: the woken pad is handed byte for byte the Link Key Notification value it produced at pairing, confirmed against the bytes read back out of /root/ble/br_keys.bin, and ends the link with Auth Complete 0x13 anyway, so the codec, slot and card are faithful; the two untested candidates are that the pad keeps no key at all, or that it requires the host as master, since it advertises Role switch and is master on its own links. Host tests: test_btpad_host.sh 55 checks, its fake stack now modelling the legacy event order, with both new behaviours failing under mutation. Revised 2026-11-20 (core-log entry 61): the window's pad slots, the job engine and the off flag were added and host-tested (test_btpad.sh 90 checks, test_btpad_host.sh 95, test_bt_port.sh 19, test_bluetooth_app.sh passing, 21 mutations all caught) and installed as 1a0fa8d-dirty.3acbaae, where both saved pads loaded from the old br_keys.bin as on and the desktop came up; pairing, Off, On and Forget from the window have not yet been tried on the board. Revised 2026-11-20 (core-log entry 62): the operator passed the window on the board with the same firmware 1a0fa8d-dirty.3acbaae: all five slots shown, the 8BitDo re-paired into Pad 1 with Pair... from Switch-mode pairing and used on the desktop, a woken pad refused while Pad 1 was off and reconnecting once it was turned on, Pad 2 (the Wii U Pro) forgotten, and Pad 1 reconnecting after a relay power cycle. Revised 2026-11-20 (core-log entry 64): the stick handling moved unchanged into ports/bl616/tang_pad_stick.c, with tang_btpad_axis_counts and tang_btpad_sticks kept as calls to it, so test_btpad.sh's 90 checks pass as before; the 8BitDo was an optional item of that cycle's board test on firmware 0839523-dirty.cf58fb6, which the operator passed without naming it. Revised 2026-11-20 (core-log entry 65): the operator confirmed the 8BitDo over Bluetooth works on that firmware. Revised 2026-11-21 (core-log entry 66): in TinyNES the 8BitDo had worked only as home, because nothing carried its other buttons to a core; the core word, home's tap and the 0x09 sender were added, host-tested (test_btpad.sh 119 checks, test_btpad_host.sh 104, test_osd_desk.sh 149, ten mutations all caught) and installed as e674376-dirty.d7be480 with TinyNES's 0x09 receiver, and the operator passed the 8BitDo in a TinyNES game alongside the wired Classic."

- record_id: BLE-024
  kind: TOOLCHAIN
  topic_id: BLE
  title: "An auth callback table that sets pincode_entry without cancel is refused, and the refusal answers every Classic PIN request negatively"
  status: VERIFIED
  verified_date: 2026-11-19
  statement: "In Bouffalo SDK 2.3.36's blestack/src/host/conn.c, bt_conn_auth_cb_register() returns -EINVAL whenever an interactive callback is set and cb->cancel is NULL, the test being `!cb->cancel && (passkey_display || passkey_entry || passkey_confirm || pincode_entry || pairing_confirm)`. A refused table leaves bt_auth as it was, NULL when nothing had been registered, and bt_conn_pin_code_req() then takes its else branch and calls pin_code_neg_reply(), so the peer's PIN Code Request is answered negatively instead of reaching the host. The refusal is otherwise silent: its only sign is that one call's return value."
  consequence: "A port that answers a Classic PIN request must set .cancel as well as .pincode_entry, even though the stack never calls cancel on a Classic link, the LE SMP code being its only caller, or the callback never fires. The IO capability is unaffected, because bt_conn_get_io_capa() reads passkey_display, passkey_entry and passkey_confirm only, so adding cancel leaves Secure Simple Pairing at NoInputNoOutput and a Switch-mode pad's Just Works pairing unchanged. tang_ble.c's hid_register_callbacks() keeps the result and `ble` reports whether the table was accepted, so a future refusal is visible from the console rather than only in boot output."
  sources:
    - "Bouffalo SDK 2.3.36 components/wireless/bluetooth/blestack/src/host/conn.c: bt_conn_auth_cb_register(), bt_conn_pin_code_req(), bt_conn_get_io_capa()"
    - "Bouffalo SDK 2.3.36 components/wireless/bluetooth/blestack/src/host/smp.c: the only caller of bt_auth->cancel"
    - "`ports/bl616/tang_ble.c` (hid_auth_cancel, s_auth_cb, hid_register_callbacks, cmd_ble)"
  verification: "Found by reading the SDK on 2026-11-19, after a Wii U Pro Controller's control channel closed with no PIN ever noted on firmware 964a437-dirty.e446a4c (core-log entry 60). With hid_auth_cancel added and the image rebuilt, the same pairing reported the PIN request, answered it with rc 0, paired with encryption up and opened both channels; the 8BitDo still pairs by Just Works on that build, and the LE-only build compiles the change out under CONFIG_BT_BREDR."

- record_id: BLE-025
  kind: TOOLCHAIN
  topic_id: BLE
  title: "A whitelist reconnection kept one reference of its own that nothing released, leaving its object disconnected with a reference after every drop; two filled the LE pool until a reboot"
  status: VERIFIED
  verified_date: 2026-11-29
  statement: "In Bouffalo SDK 2.3.36's blestack/src/host/conn.c, bt_conn_create_le() looks the peer up with bt_conn_lookup_addr_le(), which matches any LE connection object holding a reference whatever its state, and with BFLB_BLE_PATCH_CONN_CREATE_LE_BEFORE_DISCONN_FULLY_COMPLETE_RISK defined (blestack/src/port/include/config.h) an object found in BT_CONN_DISCONNECTED makes it drop the lookup's reference and return NULL, with only a BT_WARN. Such an object is freed only when its last reference is released, and conn_new() reuses only objects with no reference, from a pool of CONFIG_BT_MAX_CONN, which is 2 with the ble1m2s1bredr1 controller library (BLE-002). A connected LE object made by bt_conn_create_le() holds 2 references, the caller's and the connected state's, and on a disconnect the stack releases both. A connection made by the whitelist initiator is created in hci_core.c's enh_conn_complete() by bt_conn_add_le() (1), which with CONFIG_BT_WHITELIST and BT_DEV_AUTO_CONN takes a second reference under a Bouffalo fix because the function ends with bt_conn_unref() (2), and set_state(BT_CONN_CONNECTED) takes the state's (3); `ports/bl616/tang_ble.c` hid_by_conn(), matching it to its armed slot in the connected callback, took a fourth with bt_conn_ref(), and the function's closing unref left 3, which `ble` listed as 'connected ref 3 held by blecombo (owned)' against a pair-made object's 2. On a disconnect the stack releases its two and the port, by its rule of not unreferencing in hid_disconnected() and hid_connected()'s failure path, released none, so hid_by_conn()'s reference stayed: the object was left 'disconnected ref 1 held by -' after every drop of a device that had reconnected by itself. hid_dev_t.conn_ref_taken now records that reference, and those two callbacks release it, and only it."
  consequence: "Before the fix, every drop of a device that had come back through the whitelist (at boot, from a saved pairing, or after any earlier drop) left one object, so the second drop since boot filled the pool of two: the device then connected at the link layer and dropped again, delivering no reports, and a pair or connect to that peer failed as '<cmd>: could not start connection', until a reboot. That is the intermittent 'Bluetooth will not connect' this record was opened for, its dependence being on how many such drops had happened since boot, and it froze TinyExult's Exult at its first conversation after two long card loads, during which the Rii K06 dropped on supervision timeouts (TinyExult EXULT-003). The port's rule stands for the references the stack owns: releasing the create_le caller's or the state's reference still underflows bt_conn_unref() and resets the board (core-log entry 28). A device that keeps its address across pairings, unlike the K06 (BLE-019), would also have met the refused connect."
  sources:
    - "Bouffalo SDK 2.3.36 components/wireless/bluetooth/blestack/src/host/hci_core.c: enh_conn_complete() (bt_conn_add_le() for the whitelist initiator, the BT_DEV_AUTO_CONN bt_conn_ref(), the closing bt_conn_unref()); conn.c: bt_conn_set_state() (the reference taken on leaving BT_CONN_DISCONNECTED)"
    - "`ports/bl616/tang_ble.c` (hid_dev_t.conn_ref_taken, hid_by_conn, hid_connected, hid_disconnected, hid_connect); TinyExult core-log entry 5 and its build/runs/dead1 and build/runs/blefix logs"
    - "Bouffalo SDK 2.3.36 components/wireless/bluetooth/blestack/src/host/conn.c: bt_conn_create_le(), bt_conn_lookup_addr_le(), conn_new(), bt_conn_set_state(), conn_cleanup(), conn_update_timeout(), bt_conn_disconnect(); hci_core.c: hci_disconn_complete(), le_enh_conn_complete(), bt_unpair(); gatt.c: bt_gatt_clear_subscriptions(); src/port/include/config.h"
    - "`ports/bl616/tang_ble.c` (hid_connect, hid_off, hid_drop_key, hid_connected, hid_disconnected, cmd_ble and conn_obj_print)"
  verification: "On this board on 2026-11-20 (core-log entry 63) with firmware 7567aa5-dirty.c80e9f3, which added the object list to `ble`, and 7567aa5-dirty.cc4e911, which also logged the objects at each step of a disconnect and forget: the leaked object and the refused connect above, the clean forgets, and the reference counts. The trace points were removed again, and 7567aa5-dirty.2d13f0d keeps the list in `ble`. Revised 2026-11-29 (core-log entry 85): on firmware c448406-dirty.131fec9 under TinyExult's Exult, after the K06 had reconnected by itself and dropped on HCI 0x08 twice, `ble` listed both pool objects 'disconnected ref 1 held by -' and blecombo waiting, with a whitelist-made object listed 'connected ref 3' before; the reference count was traced through the SDK source as the statement gives it, and on c448406-dirty.e4a6996, with conn_ref_taken released, the K06 switched off and on repeatedly reconnected every time as 'connected ref 3' and left the pool empty after each HCI 0x08 drop, and Exult kept the K06 through both its loads and Iolo's greeting, the operator reporting that it dropped a few times and always came back. The entry-63 version had parked the defect as caught once after a forget and refuted a per-disconnect leak, which it tested only for pair-made objects, forgets and a reconnect that failed with HCI 0x3E."

- record_id: TOOL-001
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "The host stack is not needed to enumerate; CONFIG_NEWLIB prevents it"
  status: VERIFIED
  verified_date: 2026-10-27
  statement: "On Bouffalo SDK 2.3.36 the CDC enumerates with the CherryUSB host stack disabled: with CONFIG_CHERRYUSB_HOST off the image carries no usb_osal_* symbols at all and the board still presents itself as ffff:5454. The OSAL is selected by its own Kconfig entry, CONFIG_CHERRYUSB_OSAL, which defaults to freertos whenever FREERTOS is on, and nothing in the device stack references it. Separately, the SDK's newlib port was found to stop the device enumerating, with or without its FatFS file layer."
  consequence: "The host stack is off in defconfig and left out of the build, which frees 47,236 bytes of .bss and 15,196 bytes of text and removes the EHCI controller, the hub class and both host globals. The earlier requirement described the older forked SDK, where the OSAL was compiled only under CONFIG_CHERRYUSB_HOST; that coupling does not exist in 2.3.36. CONFIG_NEWLIB stays off, and the shell's stdio therefore remains implemented over FatFS in ports/bl616 rather than taken from newlib."
  sources:
    - "Bouffalo SDK 2.3.36, components/usb/Kconfig: config CHERRYUSB_OSAL, default freertos when FREERTOS is on, independent of CHERRYUSB_HOST"
    - "Bouffalo SDK 2.3.36, components/usb/cherryusb/cherryusb.cmake: the OSAL source added under its own CONFIG_CHERRYUSB_OSAL test, and the host sources under CONFIG_CHERRYUSB_HOST"
    - "This board: the enumerated console and the ELF symbol tables for both builds (core-log entry 50)"
  verification: "Measured on 2026-10-27 by building the same tree with and without the host stack, then flashing the host-less image and power-cycling: the CDC enumerated, the console answered and usbstat still read the OTG block. The newlib half of the claim was established earlier by bisection and was not re-tested in this cycle. Revised 2026-10-27 (core-log entry 50): the host-stack requirement was falsified, and the mechanism it was attributed to belongs to the forked SDK."

- record_id: TOOL-002
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "The Gowin programmer's accepted IDCODEs"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "The vendored programmer accepts five parts: GW5A-25 0x0001281b, GW5AT-60 0x0001481b, GWAST-138 0x0001081b, GW5AT-138 0x0001181b and GW2A-18 0x0000081b. Anything else is reported as an unknown board and programming stops."
  consequence: "This is a second, independent way to confirm which silicon is on the bench, alongside the bitstream's own device declaration. It also means a load into the wrong board fails loudly rather than silently misconfiguring."
  sources:
    - "Tang-Control, fpga/programmer.cpp: IDCODE_GW5A_25, IDCODE_GW5AT_60, IDCODE_GWAST_138, IDCODE_GW5AT_138, IDCODE_GW2A_18, and the test in fpga_program()"
  verification: "The board reports 0x0001081b, which is the GWAST-138 entry and the only one that matches."

- record_id: TOOL-003
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "Build versions in use: SDK 2.3.36, the three prebuilt toolchains and where they come from, and the open FPGA flow's pinned forks"
  status: VERIFIED
  verified_date: 2026-10-14
  statement: "The BL616 firmware is built against upstream Bouffalo SDK 2.3.36, a shallow clone at commit 8a3df34c in ~/.cache/tangcore-dev/sdk-2.3.36 identified by its CHANGELOG's v2.3.36, with the Xuantie-900 elf newlib toolchain V2.6.1 B-20220906 (riscv64-unknown-elf-gcc 10.2.0) in ~/.cache/tangcore-dev/toolchain/bin, driven by CMake and the SDK's project.build. That toolchain directory is a git checkout of bouffalolab/toolchain_gcc_t-head_linux at c4afe91 ('update to v2.6.1 20220906'); on 2026-10-12 Bouffalo replaced that repository's history with one commit, fa91b7e, whose README points to the release tag `default` of bouffalolab/toolchain, so c4afe91 is on no branch, though GitHub still serves it by SHA. That release's xuantie-gcc-riscv-v2.6.1-linux-x86_64.tar.xz (99,375,160 B, SHA-256 83817bd7cab693fc249bb98869de5e475c1ede577f4a188869fed96c8dbb8e1a) unpacks to a tree identical file for file to the c4afe91 checkout; the `default` tag is not immutable, since its macOS asset was replaced a day after publication. The configuration comes from defconfig through the SDK's Kconfig: cmake/bouffalo_sdk-config.cmake applies generated/autoconfig.cmake after the project's proj.conf. build/generated/sdk_version.h no longer names the SDK: its PROJECT_SDK_VERSION is CONFIG_PROJECT_SDK_VERSION, an application field whose Kconfig default is 1.1.1. The previous SDK, nand2mario's fork at 7f44f9e ('fixes for C++ build', reporting 2.0.0), stays in ~/.cache/tangcore-dev/sdk for rollback only. desktop.bin is built in this project by the open flow, tools/build_desktop_core_open.sh through tools/desktop_open/build.sh, for GW5AST-LV138PG484AC1/I0: Yosys 0.69+260 (git dcd59343b) with read_slang, from oss-cad-suite 20261008 in ~/oss-cad-suite, unpacked from YosysHQ's oss-cad-suite-linux-x64-20261008.tgz (SHA-256 8fa59d93d6cadbbee352077c059f2c5b72cda301e4508d9064a23d1ec11579c7) and differing from it only in Python bytecode caches; nextpnr-himbaechel from aquasock/nextpnr at 8be8657b, built for GW5AST-138C into ~/tools/nextpnr-mathieufro by ~/tools/rebuild-nextpnr.sh; and apicula from aquasock/apicula at 04bc3c5, whose generated GW5AST-138C database deps.conf pins by digest (aecb123e44cd, reproduced from a clean worktree). The AE350 firmware inside the TinyNES core is built with xPack riscv-none-elf-gcc 15.2.0-1 in ~/tools/xpack-riscv-none-elf-gcc-15.2.0-1, identical file for file to xPack's xpack-riscv-none-elf-gcc-15.2.0-1-linux-x64.tar.gz (SHA-256 aaaa8060c914851a3e5ee1ba82cc3d6f80972f90638a05c6e823a37557a33758, matching the publisher's .sha file). Gowin EDA 1.9.11.03 (~/tools/gowin-1.9.11.03) built the NES and menu cores from nand2mario/nestang at c2450818 until core-log entry 25 retired them, and through tools/build_desktop_core.sh a Gowin build of the desktop core kept for comparison only."
  consequence: "BL_SDK_BASE and TOOLCHAIN_BIN are overridable in the environment. Since core-log entry 41 the Makefile and tools/tests/test_fat_names.sh default BL_SDK_BASE to sdk-2.3.36; before that they defaulted to the fork, and every 2.3.36 build since entry 24 passed BL_SDK_BASE explicitly. Which SDK a build used shows in the BL_SDK_BASE paths of the build output, not in sdk_version.h. deps.conf pins the three prebuilt toolchains by their archives' SHA-256 and tools/fetch-deps.sh downloads, verifies and unpacks them, so the Xuantie compiler no longer depends on the orphaned c4afe91; if Bouffalo replaces or removes the archive, the digest still identifies the right one but nothing else hosts it. tools/build_desktop_core_open.sh defaults to seed 3, which with pll_nes at PLL_R[0] reproduces the card's desktop.bin (24a11e81a46c, desktop ABI 1.3) and passes both build gates with nothing overridden, the clock-topology profile having been re-recorded from that core (core-log entry 95); seed 26 of ABI 1.2 (16c6c5998c9a) is rebuilt from commit 97cf0db with nextpnr 7d1b131c, apicula cd3893f and the chipdb 446b89c0e96e pinned there; v0.1.0's seed-1 core b9af4f06221e is rebuilt from that tag. The fork sources that nextpnr is rebuilt from, /run/media/vash/GIT/nextpnr-mathieufro and apicula-mathieufro, are on removable storage."
  sources:
    - "~/.cache/tangcore-dev/sdk-2.3.36: git HEAD 8a3df34c; CHANGELOG v2.3.36; Kconfig 'config PROJECT_SDK_VERSION' default \"1.1.1\"; cmake/bouffalo_sdk-config.cmake including generated/autoconfig.cmake"
    - "~/.cache/tangcore-dev/sdk: git HEAD 7f44f9e 'fixes for C++ build'"
    - "riscv64-unknown-elf-gcc --version: Xuantie-900 elf newlib gcc Toolchain V2.6.1 B-20220906, 10.2.0"
    - "~/.cache/tangcore-dev/toolchain: git HEAD c4afe91cbd01bf7dce525e0d23b4219c8691e8f0, clean, origin bouffalolab/toolchain_gcc_t-head_linux; that repository's master is fa91b7e (2026-10-12, README 'We already move this. See https://github.com/bouffalolab/toolchain/releases/tag/default'), with no common ancestor with c4afe91 per the GitHub compare API; git fetch --depth 1 of c4afe91 succeeded on 2026-10-14"
    - "github.com/bouffalolab/toolchain release `default`: asset xuantie-gcc-riscv-v2.6.1-linux-x86_64.tar.xz, digest sha256:83817bd7..., updated 2026-10-12T09:49:56Z; xuantie-gcc-riscv-v2.10.2-macos-arm64.tar.xz updated 2026-10-13"
    - "github.com/YosysHQ/oss-cad-suite-build release 2026-10-08: oss-cad-suite-linux-x64-20261008.tgz, 747,604,392 B, digest sha256:8fa59d93...; ~/oss-cad-suite.tgz has the same digest"
    - "github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack release v15.2.0-1: xpack-riscv-none-elf-gcc-15.2.0-1-linux-x64.tar.gz, 433,494,794 B, digest sha256:aaaa8060..., and its .sha file"
    - "This project's Makefile (BL_SDK_BASE, TOOLCHAIN_BIN), deps.conf, tools/fetch-deps.sh, tools/build_desktop_core_open.sh (NEXTPNR_SEED default 26), tools/desktop_open/build.sh, tools/build_desktop_core.sh, BUILDING.md"
    - "~/oss-cad-suite/VERSION 20261008; yosys -V: Yosys 0.69+260 (git sha1 dcd59343b)"
    - "/run/media/vash/GIT/nextpnr-mathieufro: HEAD 8be8657b; ~/tools/rebuild-nextpnr.sh: -DARCH=himbaechel -DHIMBAECHEL_UARCH=gowin -DHIMBAECHEL_GOWIN_DEVICES=GW5AST-138C"
    - "/run/media/vash/GIT/apicula-mathieufro: HEAD 04bc3c5 'GW5AST-138C: spine select ports hold VSS, not VCC'"
    - "nand2mario/nestang c2450818e1f0c858e13c5dd16746ee5221a5c760 ('upgrade iosys', 2025-05-01), two commits behind master; third_party/patches/README.md and tangcore's gitlink name it"
  verification: "Read on 2026-10-11 from the SDK trees, the toolchain, oss-cad-suite, the build scripts and the two fork checkouts. Firmware 6715393-dirty.a597e26, built on SDK 2.3.36, runs on the board with an open-flow desktop.bin (core-log entry 40). Revised 2026-10-11 (core-log entry 41): replaced SDK 2.0.0 and 'nothing here builds FPGA logic' with SDK 2.3.36 and the fork kept for rollback, the toolchain's Xuantie identity, the open flow's pins and Gowin's remaining role; with the Makefile default changed, a build with no BL_SDK_BASE override compiled against sdk-2.3.36. Revised 2026-10-14 (core-log entry 59): added where each prebuilt toolchain comes from and its archive digest, each archive downloaded, checked against the publisher's digest, unpacked and compared with the installed tree by diff -r; recorded the Xuantie repository's rewrite; moved the fork pins from 7ed099ec and 93761f4 to the 7d1b131c and cd3893f the checkouts and deps.conf hold; named nestang's pin; and replaced 'seed 2 by default' as the build of record with the seed-1 discrepancy. Revised 2026-10-14 (core-log entry 60): the script defaults to seed 1, so the discrepancy is gone. Revised 2026-10-14 (core-log entry 67): the default is now seed 26, the board-tested ABI 1.2 core. Revised 2026-10-18 (core-log entry 95): the open flow's pins moved to nextpnr 8be8657b, apicula 04bc3c5 and chipdb aecb123e44cd, and the default seed to 3, the ABI 1.3 core of record."

- record_id: TOOL-004
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "A Gowin bitstream names its device, so images are not interchangeable"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "A Gowin project binds the device at generation time. nestang's build.tcl takes a device name and calls set_device accordingly, and for console138k that is GW5AST-LV138PG484AC1/I0 with device version B, using the 138K-specific PLL sources. The corresponding synthesis project records Device id GW5AST-138B."
  consequence: "The 60K and 138K console images are not interchangeable, and the difference is visible in the artifact rather than only in a build script. Comparing a bitstream's size and its project declaration is a reliable way to tell which device it is for."
  sources:
    - "nestang, build.tcl: the console138k branch and its set_device line"
    - "nestang, impl/gwsynthesis/nestang_console138k_ds2.prj: the Device element"
  verification: "Read from the build files; the 138K artifact is 4,593,044 bytes against the 60K image's 2,321,194, and the loaded image runs on this board."

- record_id: TOOL-005
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "The USB-enumeration bisection is kept in-tree, selected by environment variable"
  status: VERIFIED
  verified_date: 2026-10-11
  statement: "The configurations used to isolate TOOL-001 survive as three SDK config files - proj.min.conf, proj.nonewlib.conf and proj.rtos.conf - alongside the SDK's own device example vendored under ref/ as cdc_acm_template.c, ref_main.c and ref_rtos_main.c and built from inside this project. CMakeLists.txt picks them from the environment: TINYTANG_MIN, TINYTANG_RTOS and TINYTANG_NONEWLIB include their config file in place of proj.conf; TINYTANG_REF, or TINYTANG_RTOS, builds ref/cdc_acm_template.c with ref_main.c or ref_rtos_main.c in place of the firmware; TINYTANG_USB_ONLY adds -DTINYTANG_USB_ONLY=1, with which main.cpp brings up USB and then idles with no scheduler or shell. TINYTANG_NO_FS and TINYTANG_NO_SHELL were removed in core-log entry 32. The bisection was made on the SDK fork at 7f44f9e (TOOL-003). Under SDK 2.3.36 the configuration comes from defconfig through Kconfig, applied after proj.conf, so the three config files no longer change the build."
  consequence: "The negative results in TOOL-001 have a reproducible witness against the SDK they were found on: with BL_SDK_BASE set to the fork, setting a variable and rebuilding re-runs the bisection. On 2.3.36 only ref/ and TINYTANG_USB_ONLY still do what their names say; reproducing the bisection there would mean editing defconfig. Anyone removing these files or guards should know they are the evidence for why CONFIG_CHERRYUSB_HOST is set and CONFIG_NEWLIB is not."
  sources:
    - "This project's CMakeLists.txt lines 1-45: the TINYTANG_* guards and the config selection; main.cpp line 64, the TINYTANG_USB_ONLY idle loop"
    - "This project's proj.min.conf, proj.nonewlib.conf, proj.rtos.conf, defconfig and ref/"
    - "Bouffalo SDK 2.3.36: cmake/bouffalo_sdk-config.cmake including generated/autoconfig.cmake"
  verification: "The files and guards were read directly on 2026-10-11. ref/ was refreshed for 2.3.36 and enumerated on the board as ffff:ffff CherryUSB_CDC_DEMO (core-log entry 25). That the three config files produced TOOL-001's result is this project's own account and was not re-run. Revised 2026-10-11 (core-log entry 41): dropped TINYTANG_NO_FS and TINYTANG_NO_SHELL, and recorded that the config files reproduce the bisection only on the fork."

- record_id: TOOL-006
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "This project's host-side tools, and what they need"
  status: VERIFIED
  verified_date: 2026-10-11
  statement: "The board-facing tools are Python scripts in tools/ that need pyserial: tinytang_flash.py writes a firmware image to the BL616 over the CDC with no BOOT button involved, tinytang_put.py puts a file onto the SD card, tinytang_run.py runs shell commands on the board and streams their output, and tinytang_console.py is the console guard they share (TOOL-011). ble_trace_to_btsnoop.py needs no hardware: it turns the text of the board's `bletrace dump` into a btsnoop file (monitor datalink 2001) that `btmon -r` decodes. The board records only while `bletrace clear` has allocated its 16 KB buffer, and `bletrace free` returns it to the heap (BL6-010). The other scripts in tools/ generate test files or check the tree. The retired Tang-Control helpers are recorded separately in TCTL-010. A build machine therefore needs Python with pyserial in addition to the SDK and the RISC-V toolchain of TOOL-003."
  consequence: "These are the only supported ways to reflash the board and to place files on the card. tinytang_flash.py needs the CDC port free and a power cycle afterwards (FLS-002), and a live screen session holds the port; run without a terminal it needs --yes, or its confirmation prompt blocks while holding the port. One command's console output is cut off after about 4.5 KB, pacing the output does not help, and shell redirection does not capture tdsh_printf, so `bletrace dump` is fetched in ranges (`bletrace dump <from> <count>`, 80 packets at a time) and the pieces joined. tinytang_run.py's --seconds is a window for streaming output after the command, not a delay, and Bluetooth log lines are handed out once, so its output is saved to a file whole before it is filtered."
  sources:
    - "This project's tools/: tinytang_flash.py, tinytang_put.py, tinytang_run.py, tinytang_console.py, ble_trace_to_btsnoop.py"
    - "This project's README.md: 'Python with pyserial for the tools in tools/'"
    - "This project's ports/bl616/usb_cdc_bl616.c console_flush() and ports/bl616/tang_ble_trace.c"
  verification: "All board-facing tools were used against this board. On 2026-10-11 a 227-packet trace dumped whole came back cut at 137 lines (about 4.5 KB) with or without a one-tick pause per line, and fetched in three ranges came back complete, identical where they overlapped and in time order; the converter's output was decoded by btmon 5.85 (core-log entry 14). Revised 2026-10-11 (core-log entry 14): the record listed only three tools. Revised 2026-10-12 (core-log entry 42): the trace buffer became an on-demand allocation."

- record_id: TOOL-007
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "The vendored Gowin JTAG programmer is Apache-2.0, from nand2mario via Tang-Control"
  status: VERIFIED
  verified_date: 2026-10-03
  statement: "ports/bl616/tang_jtag_programmer.c is nand2mario's bit-banged GPIO JTAG programmer for Gowin GW5A and GW2A, (c) 2025.2, licensed Apache-2.0, itself based in part on openFPGALoader by Gwenhael Goavec-Merou. It was taken from Tang-Control's fpga/programmer.cpp and used unmodified apart from its include list. ports/bl616/tang_jtag_glue.h supplies what it expected from its own tree - the console, the card file, the GPIO device handle, and stubs for the FPGA UART bookkeeping - and documents that provenance."
  consequence: "This is working code inherited from the previous firmware rather than reimplemented, so a claim that only board knowledge was carried over is not quite right: the programmer is a translation unit. Its licence is Apache-2.0 and travels with the file, which is a different licence from the MIT TinyDesk shell submodules (TDSH-004, TDESK-013)."
  sources:
    - "This project's ports/bl616/tang_jtag_programmer.c: the Apache-2.0 header, the 2025.2 nand2mario copyright and the openFPGALoader attribution"
    - "This project's ports/bl616/tang_jtag_glue.h: the provenance comment"
  verification: "Read from the file header and the glue header in the tree. The programmer is exercised on every tangload, which reports ID=0001081b (DEV-001)."

- record_id: TOOL-010
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "A patch is no longer recognised once later work edits the lines it added"
  status: VERIFIED
  verified_date: 2026-10-04
  statement: "scripts/apply-nestang-patches.sh decides whether a carried patch is already applied by asking git to reverse-apply it. That works while the patch's surroundings move, and it stops working the moment a later cycle edits the lines the patch itself added, because the reverse check requires those lines to be present verbatim and the forward check requires them to be absent. Neither is true, so the patch can be neither applied nor recognised."
  consequence: "The nestang series and its applier were retired in core-log entry 25; the rule stands for the TinyDesk and shell appliers. This happened on the pointer-mode cycle, which rewrote an assign that patch 0004 had introduced, and it stopped the core build outright. The script now falls back to presuming a series is applied when the tree has local changes, while still failing hard on a clean tree where a non-applying patch is a genuine fault. The guarantee that the series is correct is therefore not this check but the reconstruction test: apply every patch in order to a fresh clone and compare the result byte-for-byte with the tree, which is what is run before each patch is committed."
  sources:
    - "This project's scripts/apply-nestang-patches.sh: the strict pass, the -C1 fallback, and the local-changes presumption"
    - "third_party/patches/0004-keyboard-link.patch, whose added lines 0006 rewrote"
  verification: "Bitten once and fixed: the build failed with 'does not apply cleanly' on patch 0004 while the same series applied cleanly to a fresh clone. The reconstruction test then passed for all six patches with the tree reproduced byte-for-byte."

- record_id: TOOL-011
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "The console's input is exclusive, so the tools ask the board what holds it"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "The CDC console is one byte stream with one reader at a time: at the shell prompt a byte is part of a command line, while the desktop runs it is a keystroke into whichever window has focus, and while a command such as tangput runs it is that command's data. Nothing on the wire distinguishes them. The firmware therefore answers a status probe that never reaches any reader: the USB receive interrupt takes ESC [ ? 7 7 n out of the input, and the next task to read the console replies ESC [ ? 7 7 ; <state> n, with 1 at the shell prompt, 2 while the desktop runs and 3 for a command that reads the console. A command that reads nothing does not answer until it ends."
  consequence: "Before the probe the console had no such answer, and a raw upload sent while the desktop held it became keystrokes: on 2026-10-04 a 131088-byte ROM produced root-directory entries named new.txt and New folder with binary data for names and damaged the allocation table until /cores, /scripts and /roms were unreachable, with no error on either side; the recovery is fsck.vfat from a PC before any reformat. The first guard, in tools/tinytang_put.py, looked for the desktop's drawing on USB and sent a carriage return to wake a prompt. Once the desktop's drawing left USB (USB-007) it could not see the desktop, its carriage return was Enter in whatever window had focus, and with the Terminal window open the shell in it printed a real prompt to USB, so the guard could pass with the desktop up. USB-007 suggested following the desktop's start and exit lines instead; asking the board was chosen because it types nothing and does not depend on having seen the start of the session. tools/tinytang_console.py's require_shell() is used by tinytang_put.py, tinytang_flash.py, phosphor_format_sweep.py and tinytang_run.py, which had no guard before and now asks before each line, so a second command waits for the first to end. No answer is treated as not ready, which also covers a firmware that predates the probe; flashing the first firmware with the probe needed the old guard and the user's word that the console was at a prompt. The probe is matched within one USB packet, so a lone Esc typed at a terminal is not held, and tangput turns the matching off while it receives, because a file may contain the sequence."
  sources:
    - "This project's ports/bl616/usb_cdc_bl616.c: usbd_cdc_acm_bulk_out()'s probe matcher, tdsh_bl616_console_set_raw() and the reply in tdsh_bl616_console_read_byte()"
    - "This project's ports/bl616/tdsh_platform_bl616.c: tdsh_bl616_console_state(), set around bl616_readline and, through tdsh_bl616_console_set_desktop(), around desktop_run() in td_desktop_bl616.c"
    - "This project's tools/tinytang_console.py: PROBE, REPLY, console_state() and require_shell()"
  verification: "The FAT damage was read back from the board on 2026-10-04, and the same send succeeded once the desktop was exited. Exercised on this board with firmware e912c5d-dirty.3417d90, 2026-10-05: state 1 at the prompt; no answer within 1 s during 'sleep 5' and state 1 4.8 s later, when the prompt returned; tinytang_run.py held a second command until 'sleep 3' ended; a 6120-byte file holding twenty copies of the probe arrived whole through tangput; and with the desktop and its Terminal window up the answer was 2, tinytang_run.py and tinytang_put.py both refused, and the user saw nothing typed on screen. State 3 was not observed, since no command that reads the console was running during the probe; the busy case was seen only as no answer. Revised 2026-10-11 (core-log entry 10): folded in the upload incident from the retired TOOL-009."

- record_id: TOOL-012
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "One-wire debugging reaches the FPGA directly, and nothing of TinyTang or TinyDesk"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "With the board in one-wire mode (BRD-006) the host drives the FPGA without the BL616's firmware in between. JTAG is FT2232 interface 0: openFPGALoader v0.13.1 with -c ft2232 --detect scanned the chain at 6 MHz and reported one Gowin GW5AST-138, IDCODE 0x0001081b (TOOL-002), and programmed nothing. Loading a core is an SRAM load and must use the .fs stream; a raw .bin is shifted in but does not start the FPGA, which leaves it unconfigured and the UART silent. The FPGA UART is interface 1, /dev/ttyUSB1, at 2,000,000 baud with the same 0xAA len_hi len_lo type framing the BL616 uses: the core-ID request AA 00 01 01 was answered AA 00 02 01 00, core 0. A core speaks only when asked, so four seconds of listening at 2 Mbaud and at 115200 with nothing sent returned no bytes; that silence is not evidence either way."
  consequence: "One-wire is for the FPGA alone: identifying it, loading a bitstream into SRAM, and the 0xAA and extended (0x10) protocols from the host, which is how Tang-Phosphor developed its core (tools/fpga_uart.py, scripts/flash-otg.sh, scripts/uart_probe.py). It cannot see TinyTang or TinyDesk at all: the CDC, the shell, the status probe, tinytang_put/run/flash.py, phosphor, tangload and nesload all need two-wire. It also cannot inspect a fault reached under TinyDesk, because getting into one-wire takes a cold power-up that puts the FPGA back on its own core, and a core loaded over one-wire is replaced at the next two-wire boot when boot.tdsh loads the desktop core. The port is opened with DTR and RTS held low so opening it moves no control line; with the BL616 running the debugger, the host is the only other party on the UART."
  sources:
    - "Observed on this board, 2026-10-05: openFPGALoader --detect output; AA 00 01 01 sent once on /dev/ttyUSB1 at 2 Mbaud and the five reply bytes; udevadm interface numbers for ttyUSB0 and ttyUSB1"
    - "Tang-Phosphor, scripts/flash-otg.sh and tools/fpga_uart.py at 532e19d; its core-log entry 29 for the .fs-versus-.bin cause"
    - "This project's ports/bl616/tang_fpga_link.h: the frame layout and FPGA_CMD_CORE_ID 0x01"
  verification: "JTAG detect and the core-ID round trip were run on this board on 2026-10-05 with no change to the FPGA, which answered core 0 before and after. The .fs requirement is Tang-Phosphor's finding and was not repeated here, since no core was loaded over one-wire."

- record_id: TOOL-013
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "The one-wire core loop: deploy over JTAG, then debug and exercise over the UART"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "With the board in one-wire mode (BRD-006) a core is deployed, debugged and exercised from the host with no BL616 firmware involved. Deploy: Tang-Phosphor's scripts/flash-otg.sh <image>.fs runs oss-cad-suite's openFPGALoader v1.1.1 with -b tangmega138k and loads SRAM; the merged place3 image (build/merged/place3/tang_phosphor_merged.fs, 39929717 bytes, whose .bin twin is the card's phosphortang.bin at 4987082 bytes) loaded in 17 s. The script has no execute bit, so it is run with bash. Identify: AA 00 01 01 on /dev/ttyUSB1 at 2 Mbaud answered AA 00 02 01 50, core 0x50. Debug: tools/fpga_uart.py peek and poke work over the extended 0x10 channel; the scratch register 0x0020 (docs/debug-registers.md) took 0xC0FFEE42 and 0x12345678 and read both back, and was restored to 0. Exercise: scripts/play_stream.py --tpi <player> --input <file> sets cpu_mode, restarts the AE350 loader, streams the player and then the file, and polls 0x4020 for the run to complete; the qualified player (PHOS-008) took 10.1 s and a 402304-byte test.mp3 4.0 s, and the core then reported 441000 samples played at 0x68, 0 underruns at 0x6c and 44100 Hz at 0x70, with one completed run in 0x4020."
  consequence: "This is the loop for working on a core by itself: rebuild, SRAM-load, peek and poke its registers, stream to it, all without touching the card or reflashing anything, and a power cycle with the power input returns the board to TinyTang with the core gone, since SRAM loads are volatile. At 2 Mbaud the link moves about 85 KB/s, so the player upload dominates; the extended channel's baud switch to 5 Mbaud (EXTCTL-001 opcode 0x03) is the next speed-up and has not been tried in one-wire. Two cautions carry over from Tang-Phosphor: a .bin does not start the FPGA (TOOL-012), and the player image must be the qualified one (PHOS-008). The MP3 result equals Tang-Phosphor entry 43's figure for the same file. Whether the tone was heard cleanly was not reported by the user."
  sources:
    - "Tang-Phosphor at 9e6f183: scripts/flash-otg.sh, scripts/play_stream.py, tools/fpga_uart.py, docs/debug-registers.md"
    - "This project's tools/make_codec_corpus.sh, which regenerated test.mp3 (402304 bytes) and test.flac (131601 bytes, the size Tang-Phosphor entry 69 recorded)"
    - "Observed on this board, 2026-10-05"
  verification: "Every step above was run on this board on 2026-10-05 in one-wire mode with the reported figures read back over the UART."

- record_id: TOOL-014
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "A Pico 2 CMSIS-DAP probe on U1201: a JTAG path of its own, beside one-wire and two-wire"
  status: SOURCED
  verified_date: 2026-10-05
  statement: "A Raspberry Pi Pico 2 running CMSIS-DAP JTAG-probe firmware is wired to the FPGA module's 8-pin header U1201 (PSX-004) and plugs into the host as a separate USB device, 2e8a:000c, not through the BL616 or the FT2232. The user reports it set up and validated, and plugs it in on request. Tang-Phosphor's scripts/flash-pico.sh SRAM-loads a .fs with oss-cad-suite's openFPGALoader -c cmsisdap --vid 0x2e8a --pid 0x000c -b tangmega138k --freq 2000000 (PICO_VID, PICO_PID and PICO_FREQ override); like flash-otg.sh it refuses a .bin, which does not start the FPGA (TOOL-012). The probe bit-bangs JTAG, its clock must stay at or below 2 MHz (4 MHz and up read garbage IDCODEs), and its 64-byte bulk endpoint makes a full bitstream take about 10 to 20 minutes. Tang-Phosphor's README names its real value as GAO, Gowin's internal logic analyser, over the module's debug connector. Tang-PSX found the same probe (lonehog/JTAGprobe, CMSIS-DAP v2; TCK GP19, TMS GP14, TDI GP18, TDO GP21) under OpenOCD 0.12.0 with IDCODE 0x0001081B, where openFPGALoader 0.13.1 could not open it; Tang-Phosphor's later openFPGALoader from oss-cad-suite read the same IDCODE through it."
  consequence: "This is the third way to reach the FPGA, beside the BL616's tangload in two-wire and the FT2232 in one-wire (TOOL-012, TOOL-013). Because it is its own USB device on its own header, it is not bound to the power-input choice that makes one-wire and two-wire exclusive (BRD-006, BRD-007): Tang-Control lists Pico 2 JTAG programming as part of its two-wire debug arrangement (TCTL-005), although Tang-Phosphor's README files flash-pico.sh under one-wire. So it is the candidate for JTAG access while TinyTang runs: GAO captures, a --detect or status read that checks a tangload's result independently of the BL616's own report, or a core load when the card or tangload is in question. It is too slow for routine loads; use tangload in two-wire or flash-otg.sh in one-wire. Two rules come from PSX-004: the probe shares TCK, TMS and TDI with the BL616, so it must be idle (or unplugged) whenever TinyTang runs tangload, and only pins 2 to 5 and 8 are wired to it, never pin 1 (about 4.4 V) or pins 6 and 7 (the core UART). A core loaded through it under TinyTang replaces the running core without the firmware being told, so the desktop layer and the Phosphor playback task do not know the core changed."
  sources:
    - "Tang-Phosphor at 4936ed1: scripts/flash-pico.sh (added in 67979d8, core-log entry 30) and README.md, section 'Pico 2 JTAG probe'"
    - "Tang-PSX, .ai/core-reference.md record BRD-006 (copied here as PSX-004)"
    - "TCTL-005: Tang-Control's two-wire debug arrangement, which includes JTAG programming through a Pico 2"
    - "The user, 2026-10-05: the probe is set up, validated and available"
  verification: "Not yet run by this project. Tang-Phosphor entry 30 verified the probe against the GW5AST-138 (IDCODE 0x1081b) at 2 MHz; Tang-PSX confirmed it under OpenOCD on 2026-09-29 (its core-log entry 44). Whether it works alongside a running TinyTang in two-wire is Tang-Control's statement and has not been tried on this board."

- record_id: TOOL-015
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "Reentrant FatFS takes an RTOS mutex in every call, so no file call may run inside a critical section"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "The SDK's FatFS is R0.15 (components/fs/fatfs). With FF_FS_REENTRANT 1 every public file function locks the volume on entry and unlocks it on exit; under OS_TYPE 3 ffsystem.c implements that as xSemaphoreTake(Mutex[vol], FF_FS_TIMEOUT) and xSemaphoreGive on a FreeRTOS mutex, one per volume plus one for the system, and a take that times out makes the call return FR_TIMEOUT. FreeRTOS documents that its API functions must not be called from inside a taskENTER_CRITICAL section, where the scheduler and the tick are held off, so a take there cannot block safely and a give that wakes a higher-priority waiter yields from inside the section."
  consequence: "Since this project turned FF_FS_REENTRANT on (fatfs_conf_user.h), no f_* call may run inside a critical section. nand2mario's JTAG programmer (TOOL-007) read the bitstream with f_read inside one; it worked at the bare console, where nothing else used the card, and failed tangload from TinyDesk's Terminal, where the desktop also uses it. The programmer now reads each block outside the section and shifts it to the FPGA inside, which still keeps the shift's whole-register GPIO writes free of interruption. FF_FS_TIMEOUT is in ticks, 1000 here, so a task that holds the volume for longer than a second makes the other user's call fail rather than wait."
  sources:
    - "Bouffalo SDK 2.0.0 at 7f44f9e (TOOL-003): components/fs/fatfs/ff.h (R0.15), ff.c lock_volume and unlock_volume, ffsystem.c ff_mutex_create, ff_mutex_take and ff_mutex_give under OS_TYPE == 3"
    - "FreeRTOS kernel reference, taskENTER_CRITICAL(): FreeRTOS API functions must not be called from within a critical section, https://www.freertos.org/Documentation/02-Kernel/04-API-references/04-RTOS-kernel-control/01-taskENTER_CRITICAL_taskEXIT_CRITICAL"
    - "ports/bl616/tang_jtag_programmer.c, fpga_program, the JTAG_FAST path"
  verification: "Observed on this board on 2026-10-05: with FF_FS_REENTRANT on, tangload of phosphortang.bin failed from TinyDesk's Terminal and succeeded at the bare console; after the reads were moved out of the critical section it succeeded at the console and, by the user's test, from the desktop. Which of the blocked take or the yielding give broke the load was not traced; either is outside what FreeRTOS allows."

- record_id: TOOL-016
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "The SDK components this firmware links, and their licences, now including the Bluetooth stack"
  status: VERIFIED
  verified_date: 2026-10-05
  statement: "The Bouffalo SDK is Apache-2.0 for its own code but bundles third-party components under their own licences, and these are linked into this firmware: FreeRTOS Kernel V10.4.6, MIT, Copyright (C) 2021 Amazon.com, Inc. or its affiliates, selected by CONFIG_FREERTOS in proj.conf; CherryUSB, Apache-2.0, Copyright (C) 2006 Bertrik Sikken, (c) 2016 Intel Corporation and (c) 2022 sakumisu, which is the device CDC console and the FreeRTOS OSAL hosting it; FatFs R0.15 w/patch3, Copyright (C) 2022 ChaN, whose condition reaches only source redistribution. Since blescan and blekbd (BLE-002) the firmware also links the SDK's Bluetooth stack, in three parts. The host, libblestack.a built from the SDK's source, is derived from Zephyr's Bluetooth host: its linked files are Apache-2.0 by SPDX tag, copyright Intel Corporation 2015-2018, Nordic Semiconductor ASA 2016-2017, Wind River Systems 2011-2014 and 2016-2017, Oticon A/S 2019 and Vinayak Kariappa Chettimada 2016, with Bouffalo Lab port files (2018, 2019) that carry no licence header. Inside the host, pairing's cryptography is TinyCrypt, Copyright (C) 2017 Intel Corporation under a BSD-3-Clause text; micro-ecc, Copyright (c) 2014 Kenneth MacKay under a BSD-2-Clause text, in ecc.c, ecc_dh.c, ecc_dsa.c and ecc_platform_specific.c; and ctr_prng.c, Copyright (c) 2016 Chris Morrison under a BSD-2-Clause text. All three BSD texts require a distribution in binary form to reproduce the notice, conditions and disclaimer in its documentation. The controller, libbtblecontroller_bl616_ble1m10s1bredr0.a, and the radio's libbl616_phyrf.a and librfparam.a are prebuilt binaries with no licence of their own; the controller's port file btblecontroller_port_uart.c reads 'Copyright (C) RivieraWaves 2009-2015', so the controller is CEVA RivieraWaves IP, and the SDK's root Apache-2.0 is the only grant found covering its redistribution. Not linked: the SDK's LVGL, TJpgDec, mbedTLS, littlefs and multimedia codecs."
  consequence: "Naming the SDK is not naming what the SDK carries. The firmware image is a binary distribution of all of these, so FreeRTOS's MIT text and the BSD notices must travel with it: their texts are reproduced verbatim in LICENSES/BSD-3-Clause-tinycrypt.txt, LICENSES/BSD-2-Clause-micro-ecc.txt and LICENSES/BSD-2-Clause-tinycrypt-ctr_prng.txt, and THIRD_PARTY.md names every part of the stack and its holders. Anyone publishing a firmware image should ship THIRD_PARTY.md and LICENSES/ with it. Whether CEVA or Bouffalo place any condition on the controller blob beyond the SDK's Apache-2.0 is not stated anywhere in the SDK; if a release ever depends on that, ask Bouffalo rather than infer it. Enabling CONFIG_BT_SETTINGS, mbedTLS or another SDK component later adds that component's licence at that moment."
  sources:
    - "build/build_out/tinytang_bl616.map: the 38 libblestack.a objects linked, and the controller, phyrf and rfparam archives"
    - "Bouffalo SDK at 7f44f9e (TOOL-003), components/wireless/bluetooth/blestack/src: the copyright and SPDX lines of each linked object's source; src/common/tinycrypt/source/aes_encrypt.c, ecc.c and ctr_prng.c for the three BSD texts"
    - "Bouffalo SDK components/wireless/bluetooth/btblecontroller/btblecontroller_port/btblecontroller_port_uart.c: 'Copyright (C) RivieraWaves 2009-2015'"
    - "Bouffalo SDK root LICENSE: Apache-2.0; the SDK's only per-component licence files are for MQTT-C, TinyMaix, cmake and pikapython, none linked here"
    - "Bouffalo SDK components/os/freertos/tasks.c: 'FreeRTOS Kernel V10.4.6 / Copyright (C) 2021 Amazon.com, Inc. or its affiliates. / SPDX-License-Identifier: MIT'"
    - "Bouffalo SDK components/usb/cherryusb/core/usbd_core.c: the Apache-2.0 SPDX line and the three copyright holders"
    - "Bouffalo SDK components/fs/fatfs/ff.c: 'FatFs - Generic FAT Filesystem Module R0.15 w/patch3' and ChaN's condition"
    - "This project's proj.conf: set(CONFIG_FREERTOS 1)"
  verification: "The linked-object list was taken from this build's map, and each object's source header was read from the SDK; the LICENSES texts were extracted programmatically from the SDK files named above, comment markers removed and wording unchanged. strings over the controller and PHY archives found no licence or copyright text. The FreeRTOS, CherryUSB and FatFs lines were read from the SDK's own source headers on 2026-10-03, and the not-linked list was checked against this project's configuration and sources. Revised 2026-10-11 (core-log entry 10): folded in the retired TOOL-008, so this record stands alone."

- record_id: TOOL-017
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "The open-flow desktop core drives HDMI and VGA with the apicula fork at 93761f4 or later and nextpnr rebuilt against its chipdb; the fault was the packer's IOLOGIC encoding and the cell-to-HCLK-block map, never the clock network"
  status: VERIFIED
  verified_date: 2026-10-11
  statement: "GW5AST-LV138PG484AC1/I0 revision C, open flow (yosys, the nextpnr-himbaechel fork, the apicula fork aquasock/apicula epic/gw5ast138c).  Before fork commit 1c2b6cb the packer wrote three things differently from Gowin EDA 1.9.11.03, each decoded with gowin_unpack and each fatal to HDMI on the board: (1) an OSER10's aux IOLOGICB was left empty, where the vendor writes CLKOMUX=ENABLE, LSRIMUX_0, OCLKCE=CE, WRFCLKSEL=UNK102 and the main half's FCLKSEL values -- at right-edge and bottom-edge cells, single-ended or differential, and in the fork's own io_ser oser10-default shape rebuilt today, which retracts fork commit 84dddea for OSER10; (2) an OSER10's main half lacked HWL=TRUE and carried LSROMUX_0, and a gearbox whose FCLK is on HCLK lane 0 lacked FCLKSEL0=HCLK0 and FCLKSEL3=HCLK0_ (lane 2 has no rows for them); (3) an ODDR's LSROMUX_0 was emitted as the int 0, which has no row, so the table's negative-key fuse was written instead ((21,66) on tile type 247, (11,134) on 245/232).  1c2b6cb fixes all three.  A fourth fault was in the fork's chipdb: gw5_hclk_arcs split each long side between its two HCLK blocks at the row-63 inter-HCLK bridge, so io2hclk served rows 55 to 61 -- among them (57,181), the red TMDS serialiser, K17/J17 -- from blocks 0 and 1, nextpnr routed that serialiser's FCLK through block 1 lane 2, and HDMI was blank unless FCLKSEL0=HCLK0/FCLKSEL3=HCLK0_ were hand-added at R58C182 and R59C182.  A Gowin sweep of one OSER10 along both long edges, decoded only, served rows 41 to 52 from blocks 0/1 and rows 55 to 64 from blocks 2/3, with no fuses in the bridge cell; rows 53 and 54 cannot host an OSER10.  The split is the block midpoint, row 54, and fork commit 93761f4 makes it so, moving rows 55, 57, 59 and 61 on both edges and nothing else.  With it nextpnr places all three TMDS serialisers on block 3 lane 2, which carries no lane-0 bits, and HDMI works; the vendor uses lane 0 of the same block.  The bottom side's split (column 90/91) is unmeasured."
  consequence: "tools/build_desktop_core_open.sh is the build of record; it needs the apicula fork at 93761f4 or later, its chipdb regenerated, and the nextpnr fork rebuilt against that chipdb (~/tools/rebuild-nextpnr.sh).  tools/desktop_open/build.sh packs with the plain gowin_pack and adds no fuses.  The design is TinyTang's own, fpga/desktop/ with top module desktop_top and no nestang patches; on that netlist before the HDMI PLLs moved, every seed from 1 to 32 with pll_nes at PLL_R[0] failed timing, so from 2026-10-11 to 2026-10-13 fpga/desktop/desktop.cst placed pll_nes at PLL_L[0] and the build defaulted to seed 2, producing desktop.89f3ae9350c4.bin (desktop.6639878beff9.fs), now kept on the card as desktop.bin.pre-thermal-fix (7b21952ec575, the seed-17 nestang-netlist core, is kept as desktop.bin.pre-cleanup).  In that core the main clk reaches its 1199 sinks over fabric because the stock router refuses the MPLLCLKOUT0 to TLPLL0CLK0 hop, and it must stay so: every core that carried clk over TLPLL0CLK0, wholly (global resources only, setup and hold met) or in part (SPINE8 alone), loaded with a dead clk domain, because the chipdb's TLPLL0CLK0 to spine to quadrant-bridge model does not match the silicon (the centre SPINE8 to SPINE10 and SPINE16/18/19 are the same nodes as CBRIDGEOUT_TOP0..2 and CBRIDGEOUT_BOTTOM0/2/3, and Gowin's own build adds GT10 <- CBRIDGEOUT_BOTTOM0 at R28C87 and SPINE16 <- BRMDCLK1_BOT, which the chipdb does not model).  Writing PLL attribute 211 = 2 (DISABLE), the one PLL-attribute difference from Gowin, onto every PLL kills the HDMI pixel PLL too and must not be done.  hclk5 on fabric and the HCLK fabric entry work as they are, so the dark-HDMI fault needed no clock-network change; a later, separate thermal fault did.  fpga/desktop/desktop.cst now moves pll_27 and pll_hdmi to PLL_R[1] and PLL_R[3], pins div5 to RIGHTSIDE[4], sends the TMDS clock lane through a fourth OSER10, and moves pll_nes to PLL_R[0] so that `clk` enters the clock plane through TRPLL0CLK0 instead of the dead TLPLL0CLK0; that build passes setup and hold at seeds 1-4, and the user held the desktop picture clean to 60.4 C where the previous image was distorted by 55 C (core-log entry 52).  Its seed-1 core, desktop.b9af4f06221e.bin (desktop.7453ad6c9400.fs), was the card's desktop.bin from 2026-10-13 (core-log entry 53) and is the core v0.1.0 shipped. Desktop ABI 1.2 (the OLED's three font sets, core-log entry 67) changed the netlist, and no seed of it from 1 to 37 kept the pixel clock's fabric fallbacks at that core's 1; 21 met setup and hold. The best of them by that count, seed 6 (4 fallbacks), loaded with HDMI synced at 720p and black and the UART silent, so its clk domain was dead. Its clk route differs from the two working cores' (seed 1 of the ABI 1.1 netlist and seed 26 of the ABI 1.2 one) only in going through SPINE17 <- CBRIDGEOUT_TOP2 at X94Y81 and six GT00 <- SPINE17 taps; both working cores take TRPLL0CLK0 through SPINE8 and SPINE10 to SPINE16 <- CBRIDGEOUT_TOP0 and SPINE25 <- CBRIDGEOUT_TOP2 and never SPINE17, and only seeds 10 and 26 of the 37 avoid SPINE17. That SPINE17 hop is a lead for one more mis-modelled bridge node, not a finding: it rests on two dead cores and two working ones, and the ABI 1.1 netlist's seed 1 also lacks it. Since core-log entry 68 tools/desktop_open/clock_route_hops.py, step 2d of tools/desktop_open/build.sh, reads clk's route from pnr.json; since core-log entry 70 it refuses the build when any pip touches SPINE17 unless ALLOW_SPINE17_CLOCK is set, because seed 16, chosen for that hop, was loaded on the board on 2026-10-14 and failed as seed 6 did -- HDMI synced at 720p and black with the UART silent, while seed 26 answered on the same path -- so two dead cores now share the hop against two working ones; it flags seeds 6 and 16 and passes 10 and 26. Seed 26, desktop.16c6c5998c9a.bin (desktop.be6f111c0b53.fs), has 21 pixel-clock fallbacks, 11 of them in the HDMI text layer; the user accepted HDMI, VGA and all three OLED font sets, and a boot at 67.3 C, and it is the card's desktop.bin and the build's default since core-log entry 67, with tools/desktop_open/clock_profile.json recorded from it. clk is on global resources only through TRPLL0CLK0 there too, where the same verdict through TLPLL0CLK0 is the dead route above, so the topology gate tells neither apart and pll_nes must stay at PLL_R[0]; a changed netlist needs a seed sweep and a board test, not only the gates.  The 2026-10-11 image cannot be rebuilt: apycula's chipdb was then an untracked build product, every copy on this machine regenerates to a database that differs from that day's, and rebuilding it with the fork at 93761f4 and its own era's nextpnr gives a different timing model and routes `clk` on global resources.  The current image is rebuilt bit for bit by the default build against the chipdb deps.conf pins (446b89c0e96e), as v0.1.0's seed-1 core is from that tag.  tools/build_desktop_core.sh (Gowin) is kept only as a comparison build, and fpga/hdmi_test/ with tools/build_hdmi_test.sh (HDMI_TEST_RED_BALL, HDMI_TEST_FREE_BALLS), tools/bitstream_tile_diff.py and tools/gowin_pack_transplant.py are the instruments that found this."
  sources:
    - "This project's tools/build_desktop_core_open.sh, tools/desktop_open/build.sh, tools/gowin_pack_transplant.py, tools/bitstream_tile_diff.py, tools/build_hdmi_test.sh, fpga/hdmi_test/ and fpga/desktop/desktop.cst"
    - "Gowin EDA 1.9.11.03 builds of a one-PLL probe with CLKOUT0 on PLL_L[0] driving fabric, decoded with the fork's gowin_unpack against the open-flow core's PLL tile R28C2 and clock pips"
    - "aquasock/apicula epic/gw5ast138c 1c2b6cb and 93761f4, apycula/gowin_pack.py: GW5AST_138C.get_out_iologic_attrs, fclk_lane_attrs, oser10_aux_attrs, get_IOLOGIC_DUMMY_fuses; apycula/chipdb.py: gw5_hclk_arcs; tests/test_io_iologic_138c.py; fuzz/gw5ast138c/shapes/io_ser.py and io_basic.py"
    - "Gowin EDA 1.9.11.03 builds of fpga/hdmi_test/ (differential, single-ended, ball AA9, pinned dividers, red's OSER10 swept over rows 41 to 64 of both long edges) and of io_ser oser10-default, decoded with the fork's gowin_unpack"
  verification: "On this board on 2026-10-11, each test preceded by a Gowin control the user confirmed (core-log entries 33 to 39): open-flow test cores with the hand-added fuses and then with the fixed packer alone -- byte-identical for OSER10 at 480p (c02147242cb5) and 720p (c32651b53b9e) -- showed bars on HDMI and VGA; the fixed packer's ODDR core (0863cccdfdcc) showed bars; the desktop core from the fixed packer alone (3a9decc7a3ba) showed VGA and blank HDMI; with the four R58/R59 fuses added (67583d390cdc) it showed the console mirrored on HDMI and VGA; and with the corrected map and no added fuses (7b21952ec575) it showed the desktop on HDMI and VGA.  Revised 2026-10-11 (core-log entry 38): the packer faults are fixed in the fork and the remaining fault is the io2hclk map; entry 37's record had the 33 fuses as the fix.  Revised 2026-10-11 (core-log entry 39): the io2hclk map is corrected and the interim fuses are gone.  Revised 2026-10-11 (core-log entry 40): with each test preceded by the user's confirmation of the control core, the TinyTang-netlist cores that routed clk over TLPLL0CLK0 (rel1 global-only, S on SPINE8) and the attribute-211 core (D) showed no desktop, D not even HDMI sync, while desktop.89f3ae9350c4.bin, pll_nes at PLL_L[0], seed 2, clk on fabric, showed the desktop on HDMI and VGA and, copied to desktop.bin and loaded, declared the tang.ini sockets (0xc0 = 0x0230). Revised 2026-10-13 (core-log entry 47): the card's folders moved under the shell's home, /root (cores, scripts, music, ae350, ble and demos, with ROMs in /root/data/nes), and the firmware's paths followed; the paths above are the new ones. Revised 2026-10-13 (core-log entry 50): the card's desktop core shows the same temperature-dependent HDMI glitch that TinyNES's DEV-018 records, seen by the user on a hot board and clear again on cooling, and its HDMI clock-network change is the candidate fix no reviewed seed would pack. Revised 2026-10-13 (core-log entry 51): the no-clock-network-change claim is scoped to the dark-HDMI fault, since the later thermal fault did require one. Revised 2026-10-13 (core-log entry 52): the thermal fix is validated with pll_nes at PLL_R[0] and `clk` on TRPLL0CLK0, and the record now says its own build-of-record recipe does not reproduce the card's image. Revised 2026-10-14 (core-log entry 60): the build defaults to seed 1 and, with nothing overridden, passed both gates and reproduced the card's b9af4f06221e and 7453ad6c9400 bit for bit; the clock profile is re-recorded from that core, and the seed-2 PLL_L[0] core is described as the past build it is. Revised 2026-10-14 (core-log entry 67): desktop ABI 1.2's sweep of seeds 1 to 37, the dead seed-6 core with its clk route compared against seed 26 and against the ABI 1.1 seed-1 core rebuilt bit for bit in a worktree, the SPINE17 lead, and seed 26 as the board-tested build of record, rebuilt with nothing overridden to 16c6c5998c9a and be6f111c0b53. Revised 2026-10-14 (core-log entry 68): the build now warns on a clk route through SPINE17. Revised 2026-10-14 (core-log entry 70): seed 16, timing clean with clk through SPINE17, was packed as desktop.ed93285f0e65.bin (fs 4b4eafb7a455) and loaded from the card twice; each load left HDMI synced at 720p and black with the UART silent while seed 26 answered on the same path, so the check now refuses a clk route through SPINE17 unless ALLOW_SPINE17_CLOCK is set. Revised 2026-10-18 (core-log entry 94): the dead SPINE17 and SPINE18 cores are explained by unprogrammed spine select ports and logic in the select tiles (TOOL-021), not by those spines; the refusal stays until a SPINE17 core is tested. Revised 2026-10-18 (core-log entry 95): the build of record is now seed 3 of desktop ABI 1.3, desktop.24a11e81a46c.bin (desktop.d993899c24a4.fs), with clk through SPINE18 and the pixel clock on global resources only, built with apicula 04bc3c5 and nextpnr 8be8657b (TOOL-021) and rebuilt bit for bit with nothing overridden; seed 26 of ABI 1.2 is rebuilt from commit 97cf0db. Revised 2026-10-23 (core-log entry 23): the build of record is seed 3 of desktop ABI 1.5, desktop.bff603129045.bin (desktop.37935486286e.fs), from an 8-seed sweep that passed every seed, with both clocks on global resources only and no SPINE17 hop."

- record_id: TOOL-018
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "A registered command's help text must fit one `help` line, and a tool gates the width"
  status: VERIFIED
  verified_date: 2026-10-13
  statement: "The shell renders the registered command list one line per command, printing two columns of indent, the name in a ten-column field and one space before the help text: `printf(\"  \" C_CYAN \"%-10s\" C_RESET \" %s\\n\", commands[i].name, commands[i].help)` in third_party/tinydesk-shell/src/core/tdsh_builtin.c. A help text therefore has TERMINAL_COLS - 13 columns: 67 at the 80 columns the USB console and the desktop terminal use. A longer one wraps, and the wrapped line reads as though it belonged to the command under it."
  consequence: "The width is a gate rather than a style note: tools/check_help_width.py parses the registered tables in ports/, third_party/tinydesk and third_party/tinydesk-shell, names every entry over budget with its file and line, and exits nonzero, so it can gate a commit. It reads the tables rather than a compiled image, because a long string is the defect wherever it ends up. Seven of the 116 commands registered when the gate was written exceeded it and were shortened (core-log entry 57)."
  sources:
    - "This project's third_party/tinydesk-shell/src/core/tdsh_builtin.c: the command-list printf of the help listing, in its coloured and plain forms"
    - "This project's tools/check_help_width.py: the docstring's columns(help) <= TERMINAL_COLS - 2 - 10 - 1, the --cols and -v options, and its exit status of 0 or 1"
  verification: "Established in core-log entry 57 and confirmed on this board there: seven of the 116 registered commands were over budget and were shortened in place, and the user saw the help output unwrapped at 80 columns. Re-run here on 2026-10-16 with the same meaning: tools/check_help_width.py reports 137 entries, none over 80 columns."

- record_id: TOOL-019
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "The keyboard's usage table, and the key reserved for the screen swap"
  status: VERIFIED
  verified_date: 2026-10-13
  statement: "ports/bl616/tang_key.c translates the Bluetooth keyboard's HID boot report (the wired link it was written for was retired in core-log entry 25) into the ANSI byte sequences TinyDesk's input parser decodes. Its fkey_sequences table emits F1 to F11, usages 0x3a to 0x44, as ESC [ 11~ through ESC [ 23~, the forms third_party/tinydesk/src/input.c's tilde_key() already decodes to TD_KEY_F1 to TD_KEY_F11. F12, usage 0x45, is TANG_KEY_USAGE_TOGGLE (ports/bl616/tang_key.h) and is skipped before translation, so no layer ever sees it. The arrow and editing keys already used the same CSI forms."
  consequence: "The table is the one place a HID usage becomes a TinyDesk key, so a key added to it reaches both the shell and the desktop. F12's reservation is what makes it the swap between TinyDesk and a running core, and leaving it out of the table is what keeps a layer from ever receiving it."
  sources:
    - "This project's ports/bl616/tang_key.c: the fkey_sequences table, its 0x3a F1 to 0x44 F11 entries, and the skip of TANG_KEY_USAGE_TOGGLE"
    - "This project's ports/bl616/tang_key.h: TANG_KEY_USAGE_TOGGLE 0x45"
    - "This project's third_party/tinydesk/src/input.c: tilde_key() and its TD_KEY_F1 to TD_KEY_F12 returns"
  verification: "Established in core-log entry 57 and confirmed on this board there: the function keys worked with F12 still swapping the screen. Read again from this project's tree on 2026-10-16, where the table and the reserved usage are as recorded."

- record_id: TOOL-020
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "Output printed before tangload has no raster, and `osd desk on` mirrors rather than replays"
  status: VERIFIED
  verified_date: 2026-10-13
  statement: "The board draws nothing until a core is programmed, so a line printed before tangload has no raster to appear on; and `osd desk on` mirrors the console from the point it is issued forward rather than replaying what came before, because nothing was mirrored while the layer was off (ports/bl616/tang_osd_desk.c)."
  consequence: "Boot narration the user has to read must come after the core is loaded; a line placed before tangload is reachable only by someone already attached to the USB console. scripts/boot.tdsh is ordered for this, and the core's name sits in the post-load line."
  sources:
    - "This project's ports/bl616/tang_osd_desk.c: the `osd desk` command and its comments on the layer mirroring the console only while it is on"
    - "This project's scripts/boot.tdsh: the boot order the consequence describes"
  verification: "Established in core-log entry 57, where the line naming the core was moved after tangload because it could never be seen before it. Read again from this project's tree on 2026-10-16; not re-observed on hardware in this cycle."

- record_id: TOOL-021
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "GW5AST-138C select spines clock only with their select ports held at VSS and no logic in the select tiles"
  status: VERIFIED
  verified_date: 2026-10-18
  statement: "Gowin's GW5AST-138C.fse (IDE 1.9.11.03) has no VCC row for a logic cell's CLK ports. A Gowin build whose clk takes TRPLL0CLK0 -> centre SPINE11 -> CBRIDGEOUT_TOP3 -> SPINE19 (X94) and SPINE27 (X96) drives (27,94) and (81,94) CLK0 and CLK1 from VSS: N210 <= VSS at (28,94) and (82,94), arriving as N211 -> X02 -> CLK0/CLK1, with no other select-tile port programmed. apicula's fse_create_spine_select_wires (upstream 7c913a8, unchanged on upstream master on 2026-10-18) lists the ports for SPINE17 ((27|81,93) CLK1), SPINE18 ((·,93) CLK0, CLK2), SPINE19 ((·,94) CLK0, CLK1), SPINE20 ((·,93) A7, A6), SPINE21 ((·,94) A6, CLK2) and SPINE23 ((·,92) A7, A6), and nextpnr's enable_spines() ties them to the constant the table names, whose comment says VSS/GND while every entry said 1 (VCC)."
  consequence: "A VCC tie routes to a fuseless pip and leaves the port unprogrammed, and nextpnr did not keep logic out of those tiles, so every open-flow clk route through SPINE17, SPINE18 or SPINE19 loaded dead: desktop seeds 6 and 16 and entries 87 and 91's I2C cores, whose selects were unprogrammed or carried user nets. The SPINE17 refusal at step 2d and the measured-dead bridge pairs in TOOL-017 were symptoms of this, not proof that those spines or pairs are dead. apicula 04bc3c5 sets every select port to VSS (measured for SPINE19, a lead for the others that SPINE18 now supports) with tests/test_spine_select_138c.py, and nextpnr 8be8657b refuses LUT, DFF, ALU, SSRAM and wide-MUX bels in the select tiles. tools/desktop_open/clock_route_decode.py decodes a bitstream's clock pips and select ports from the vendor tables without the model's filters. SPINE17 stays dropped in the chipdb and refused at step 2d until a core using it is tested, and the core of record is still desktop.bin seed 26, built with the earlier pins."
  sources:
    - "Gowin IDE 1.9.11.03 GW5AST-138C.fse: wire tables 2 (GENERAL), 38, 90 and 91, read by tools/desktop_open/clock_route_decode.py"
    - "aquasock/apicula epic/gw5ast138c 04bc3c5: apycula/chipdb.py fse_create_spine_select_wires, tests/test_spine_select_138c.py; upstream YosysHQ/apicula master apycula/chipdb.py, same table with 1s"
    - "aquasock/nextpnr epic/gw5ast138c 8be8657b: himbaechel/uarch/gowin/globals.cc enable_spines, gowin.cc isValidBelForCellType and isBelLocationValid, gowin_utils.cc get_spine_select_tiles"
    - "Decoded bitstreams: desktop-i2c-pins-gowin (Gowin, fs in its build stage), desktop.be6f111c0b53.fs (seed 26), desktop.4b4eafb7a455.fs (seed 16), desktop.97b2295ecd08.fs (entry 91), and the entry-94 sweep build/desktop-selfix/s1..s8"
  verification: "On 2026-10-18 (core-log entry 94) the 8-seed sweep with apicula 04bc3c5 and nextpnr 8be8657b put clk on SPINE9 -> TOP1 -> SPINE18 and SPINE25 in every seed with another clock on SPINE19; each pnr.json routed every select port of a used spine to $PACKER_GND, each bitstream programmed those ports, and no logic sat in the select tiles. Seed 3, desktop.24a11e81a46c.bin, loaded after a Gowin control, answered as core 84, declared the sockets, read the DS3231 through pmodi2c, and the user accepted HDMI, VGA and the OLED. SPINE20, 21 and 23 have not carried a clock on the board."

- record_id: TOOL-022
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "The desktop core's source list is kept in two places"
  status: VERIFIED
  verified_date: 2026-10-27
  statement: "Two build paths keep their own hard-coded list of the desktop core's Verilog files: fpga/desktop/build.tcl for the vendor project, and tools/desktop_open/synth.ys for the open flow. Neither derives it from the other, and the prepare step copies the tree without rewriting either."
  consequence: "A new .sv file has to be added to both. Missing from synth.ys, elaboration fails at once with `unknown module`; missing from build.tcl, the Gowin build is quietly incomplete instead, so the two lists can drift without either path failing loudly. pmod_uart.sv needed both when it returned in ABI 1.6."
  sources:
    - "This project's fpga/desktop/build.tcl: the foreach list passed to add_file -type verilog"
    - "This project's tools/desktop_open/synth.ys: the read_slang argument list"
  verification: "Observed on 2026-10-27: adding pmod_uart.sv to build.tcl alone still failed synthesis with `unknown module 'pmod_uart'` until it was added to synth.ys as well."

- record_id: TOOL-023
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "The desktop core's timing gate read nextpnr's placement estimate whenever the routed clock failed, so no setup failure ever reached it"
  status: VERIFIED
  verified_date: 2026-11-17
  statement: "nextpnr reports each clock's maximum frequency twice, an estimate after placement and then the routed result, and prints a passing clock as `Info: Max frequency ...` and a failing one as `Warning: Max frequency ...`. `tools/desktop_open/pnr_timing.py` matched `^Info:` only and kept the last match per clock, so when the routed clock failed, its `Warning:` line was skipped and the placement estimate's `Info: ... PASS` stood. Setup failures appear nowhere else in the log: the gate's violation pattern `Setup/min time violation` is not a string nextpnr prints for setup, so hold was the only violation the gate could see. Re-read with the corrected pattern from the same logs, the ABI 1.7 sweep of 2026-11-17 still passes at all eight seeds (routed pixel clock 76.34 to 88.39 MHz), but the ABI 1.8 sweep fails at all eight, 66.68 to 71.87 MHz against 74.25, including seed 3 at 67.12 MHz, the core that was deployed and passed by the operator; its recorded 81.26 MHz was the placement estimate. The ABI 1.9 sweep passes at seed 4 only, 75.91 MHz, with 70.51 to 73.58 MHz at the others. The gate now matches both prefixes and also fails a clock whose achieved frequency is below its constraint whatever nextpnr calls it, and `tools/tests/test_pnr_timing.sh` holds three logs that pin both rules; restoring the old pattern fails it."
  consequence: "A seed sweep's timing column before 2026-11-17 is only trustworthy where the routed clock passed; any core recorded as passing the gate should be re-read from its log before its margin is relied on. Seed choice for this core is now about the routed pixel clock, where the HDMI encoder's TMDS adder chain is the critical path. The ABI 1.8 core ran on the board 7 MHz short of its constraint, which says the slow-corner model has margin on this die at room temperature, not that the margin can be spent."
  sources:
    - "`tools/desktop_open/pnr_timing.py`, `tools/tests/test_pnr_timing.sh`"
    - "Seed-sweep build logs of 2026-11-17 for desktop ABI 1.7, 1.8 and 1.9 (eight seeds each), each holding both of nextpnr's reports"
    - "Record TDESK-021 for the ABI 1.9 core"
  verification: "Observed on 2026-11-17 in the ABI 1.9 sweep: seed 3's gate printed `PASS desktop_sockets.pixel_clk 90.20 MHz` from line 17499 of its log while line 18072 read `Warning: Max frequency for clock 'desktop_sockets.pixel_clk': 72.65 MHz (FAIL at 74.25 MHz)`. All 24 logs were re-gated with the fix."

- record_id: TOOL-024
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "Pipelining the HDMI library's TMDS encoder by one clock lets every seed of the desktop core meet the pixel clock"
  status: VERIFIED
  verified_date: 2026-11-17
  statement: "On every seed of the desktop core since ABI 1.9 the pixel clock's critical path ran through `fpga/desktop/hdmi/tmds_channel.sv`: video_data's count of ones, the transition-minimised q_m, its count of ones, and the disparity accumulator, in one clock. ABI 1.9 and 1.10 met 74.25 MHz on one seed in eight by under 2 MHz, and the ABI 1.11 logic on none of sixteen (65.10 to 72.27 MHz routed). Registering q_m and its count, and delaying mode, control_data and data_island_data by the same clock, makes the channel's output the original's exactly one pixel clock later; all eight seeds of ABI 1.11 then routed the pixel clock at 86.57 to 92.99 MHz. `tools/tests/test_tmds_pipeline.sh` runs it beside the original taken from commit 31fd782 on all three channels for 200,000 cycles of random modes and pixels and requires that equality; it fails if the control or mode input is left undelayed."
  consequence: "Seed choice no longer decides whether a desktop core meets timing, and the pixel clock has about 15 MHz of margin for the next change. The whole TMDS stream is one pixel later relative to the raster, which nothing observes; an HDMI capture of the ABI 1.11 core is correct."
  sources:
    - "`fpga/desktop/hdmi/tmds_channel.sv`, `tools/tests/sim/tb_tmds_pipeline.sv`, `tools/tests/test_tmds_pipeline.sh`; THIRD_PARTY.md"
    - "Seed-sweep build logs of 2026-11-17 for ABI 1.11 before (seeds 1-16) and after (seeds 1-8) the change, read by the corrected gate (TOOL-023)"
  verification: "Built, routed and captured on the board on 2026-11-17 (core-log entry 49); the equivalence bench and two mutations of it run in the host suite."

- record_id: TOOL-025
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "tinytang_put.py failed any file the board takes over 30 s to store, because one serial write carried the whole file"
  status: VERIFIED
  verified_date: 2026-11-17
  statement: "`tools/tinytang_put.py` opened the port with write_timeout=30 and sent the file with a single `write()` call, and pyserial applies the timeout to the whole call. The shell's `tangput` stores about 1.1 to 1.3 MB/s, so a 20 MB file went in 18.4 s while a 149 MB book failed with SerialTimeoutException after 32 s every time, leaving `tangput` waiting for the rest until a power cycle. The tool now writes 1 MB at a time, so the timeout bounds a stall rather than the transfer; the 162 MB book then went in 127 s."
  consequence: "Files of any size go onto the card over USB. A failed transfer still leaves the shell's `tangput` reading the console until the board is power-cycled; the bytes reach only `tangput`, because the tool sends nothing before its ready line."
  sources:
    - "`tools/tinytang_put.py`; `cmd_tangput` in `ports/bl616/tdsh_tang_flash.c`"
  verification: "Reproduced three times and fixed on the board on 2026-11-17 (core-log entry 49)."

- record_id: TOOL-026
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "tinytang_flash.py reported the commit done before it began, and a power cycle then left a half-written firmware that only BOOT mode could fix"
  status: VERIFIED
  verified_date: 2026-11-18
  statement: "`tangflash` prints 'tangflash: OK committing' and 80 ms later calls `commit_staged_image()`, which erases and rewrites the application slot at 0x40000 sector by sector from TCM with interrupts off, about 200 sectors for an 800 KB image, and only then resets into the vendor loader, which enumerates as the FT2232 0403:6010. `tools/tinytang_flash.py` stopped waiting at the message and printed 'committed' and 'Power-cycle the board now'. A relay power cycle run straight after it on 2026-11-17 cut the commit short: read back over the ROM bootloader, the slot held the new image in sectors 0 to 136, an erased sector 137 and the old image in 138 to 196, so the board came up only as the FT2232 on every power-up. The commit routine itself is sound: it and everything it calls (bflb_flash_erase, _write, _read, bflb_irq_save, GLB_SW_POR_Reset) are at 0x62fc.... in TCM or ROM, per the image's disassembly. The tool now waits, up to 180 s, until the FT2232 has enumerated and the console has gone, says not to power off meanwhile, and only then says to power-cycle; it exits with a warning not to power off if that never happens."
  consequence: "A power cycle straight after 'OK committing' is what made a working board need the BOOT button; earlier flashes the same evening survived the same sequence only because the relay script's delay happened to outlast the commit, and core-log entry 36's unexplained loss of TinyTang also followed a tangflash. One weakness remains in the firmware: a sector that still differs after three attempts is left as it is and the reset goes ahead, with nothing reported."
  sources:
    - "`tools/tinytang_flash.py`; `cmd_tangflash` in `ports/bl616/tdsh_tang_flash.c`; `commit_staged_image` in `ports/bl616/tang_fw_update.c`; records FLS-002, FLS-003, BRD-009"
  verification: "On 2026-11-18 (core-log entry 50): the readback with BLFlashCommand --flash --read --start=0x40000 --len=0xc4500, compared sector by sector with the image that had been sent; recovery with the a1ba0eb firmware, the device's SHA-256 matching; the disassembly of commit_staged_image. The new wait has not yet been run against a commit."

- record_id: TOOL-027
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "The Classic gamepad host's host test, the two-variant firmware build, and run_all's quick mode"
  status: VERIFIED
  verified_date: 2026-11-18
  statement: "tools/tests/test_btpad_host.sh compiles the real ports/bl616/tang_btpad.c (included, not copied) against stub headers in tools/tests/stubs/btpad and a fake stack in tools/tests/tb_btpad_host.c that counts connection references exactly as Bouffalo SDK 2.3.36 does: bt_conn_create_br returns a link holding the caller's sticky and the stack's first reference, conn_complete, conn_req and hci_disconn_complete take and drop theirs in the SDK's order, and notify_disconnected drops the sticky one after the callbacks on a link the host made. An unref below zero is counted rather than asserted. vTaskDelay advances a fake clock, lets a fake pad act and runs tang_btpad_work() as tang_ble.c's background task would. Its 43 checks cover pairing with the pairing-complete event before Link Key Notification, the key on the card, reports and the key map, a pad switching off on an outbound link, a woken pad opening its own channels, a quiet one the host steps in for after 3 s, a failed connect, a stranger, keys restored at radio start, and forget; dropping the outbound reference, reading the key only at pairing complete, not waiting for the pad, not referencing an inbound link and leaking a failed connect's reference each fail it. tang_btpad.c's quoted include of tdsh_stdio_redirect.h finds the real header beside it, which maps printf to the console, so the test undefines printf after the include. tools/build_both.sh builds the default (Classic) firmware into build/ and the LE-only one (CONFIG_BTBLECONTROLLER_LIB=ble1m10s1bredr0 CONFIG_BT_BREDR=n) into build-leonly/ in parallel, prints each tinytang_bl616.bin's size and static RAM, and fails when either build fails, when tang_btpad_cmd is missing from the Classic map or present in the LE-only one, or when the project's sources warn, the vendored JTAG programmer's known warnings excepted; a warning planted in the LE-only branch failed it. tools/tests/run_all.sh --quick skips nine slow tests (seven FPGA simulations, test_script_limits and test_tinydesk_patches) unless a path each depends on, or its own script, differs from the upstream branch, counting unpushed commits, uncommitted edits and untracked files, with dirty submodules ignored because third_party/tinydesk is always patched."
  consequence: "Bluetooth glue changes can be checked on the host before a board install, the LE-only firmware cannot rot unseen while Classic is the default, and an ordinary quick check takes 23 s where the full suite takes 462 s. A quick run is not a release gate: a commit touching fpga/ or the pinned upstream trees runs those tests anyway, and a release runs everything."
  sources:
    - "`tools/tests/tb_btpad_host.c`, `tools/tests/test_btpad_host.sh`, `tools/tests/stubs/btpad/`; `tools/tests/tb_bt_port.c`, `tools/tests/test_bt_port.sh`; `tools/build_both.sh`; `tools/tests/run_all.sh`"
    - "Records BLE-021 and BLE-023 (the behaviours under test), BLE-002 (the two controller libraries)"
  verification: "On 2026-11-18 (core-log entry 58): test_btpad_host 43 checks passing and failing under each of five mutations; build_both.sh passing with images of 1,050,464 and 807,808 bytes and failing with a planted LE-only warning; run_all.sh --quick 46 of 46 with 9 skipped in 23 s, and a new file under fpga/ bringing test_desktop_link back. Revised 2026-11-20 (core-log entry 61): test_bt_port.sh was added, compiling ports/bl616/tang_bt_port.c alone against recorders for tang_ble.c and tang_btpad.c (19 checks), built with -Wno-format-truncation for the existing LE code; test_btpad_host.sh is 95 checks with the window jobs; run_all.sh --quick is 47 of 47 with 9 skipped; build_both.sh passes with images of 1,058,816 and 807,872 bytes."

- record_id: TOOL-028
  kind: TOOLCHAIN
  topic_id: TOOL
  title: "The FT2232's USB-UART can stop delivering bytes after successive FPGA loads while JTAG keeps working"
  status: SOURCED
  verified_date: 2026-12-02
  statement: "On the Tang Console's FT2232 debug bridge the UART channel stops delivering bytes after roughly every other FPGA flash, while JTAG continues to work normally; unplugging and replugging the MCU cable restores it. The source identifies no mechanism and offers no in-firmware remedy."
  consequence: "This concerns the one-wire debug path's UART, not the BL616 CDC console on ffff:5454, so its symptom is specific: JTAG answers and --detect still reports the device, but the core's link UART goes silent. A one-wire session in that state must restore the cable before the silence is attributed to the image, the baud rate, or the core, and an unattended one-wire run that sees an unexpected silence has to rule this out before it records a failed candidate. The workaround is physical, so nothing in this firmware can fix it."
  sources:
    - "philtomson/tang-console-138k-notes, README.md 'Quick facts' (MIT, 6 commits, dated 2026-09-29), fetched 2026-12-02: 'The UART channel wedges after roughly every other flash: JTAG keeps working but the serial port delivers nothing. Unplug/replug the MCU cable.'"
  verification: "Not reproduced on this project's board, and the frequency 'roughly every other flash' is the source's experience on one board (Tang Console, PCB revision 32001C), not a measured rate here. Recorded because the failure would otherwise be diagnosed as a dead core or a wrong baud. The same source's DDR3 notes were not carried here: DDR3 design belongs to the projects that build those cores, and this firmware only loads them."

- record_id: WII-001
  kind: EXTERNAL
  topic_id: WII
  title: "A Wii extension controller is woken by two register writes, and answers 0xff until it is"
  status: VERIFIED
  verified_date: 2026-10-28
  statement: "A Wii extension controller answers at 7-bit address 0x52 on the Wii's extension bus, which WiiBrew gives as 400 kHz. The documented wake-up is a write of 0x55 to register 0xF0 followed by a write of 0x00 to 0xFB; WiiBrew calls this the new initialisation, says it works on all extensions including third-party wireless ones, and says it leaves the extension bytes unencrypted, so no 0x17 transform is needed. A part that has not been woken answers 0xff for its data reads."
  consequence: "ports/bl616/tang_wiipad.c sends those two writes on the first poll after the desktop layer starts, and again whenever a six-byte data read comes back all 0xff -- which is what a controller replugged under power looks like. 0xff is therefore a sleeping part to be retried, never an absent one. The engine underneath (BRD-011) reads the way this protocol expects: it writes the register, sends STOP, waits 200 us and reads separately, and it waits for SCL to rise before timing the high half, which covers the part's clock stretching. The 100 kHz the engine runs at is an implementation choice, below the bus's rating."
  sources:
    - "WiiBrew, Wiimote/Extension Controllers, sections Registers / Initialization and Identification (The New Way), fetched 2026-10-28"
    - "TinyNES's WII-001 as carried by this file's BRD-011: wake-up 0x55 to 0xF0 and 0x00 to 0xFB, six bytes at 0xFA"
    - "This project's ports/bl616/tang_wiipad.c and ports/bl616/tang_i2c.cpp"
  verification: "On this board on 2026-10-28 (core-log entry 63), with a genuine nunchuck on the Adafruit adapter: tangi2c read 52 00 6 returned ff ff ff ff ff ff before any wake-up, and the same read returned 7b 81 b2 7e 88 eb after tangi2c write 52 F0 55 and tangi2c write 52 FB 00, with nothing else changed. This is not the same symptom as the Classic Controller's 0xff in BRD-011, which came from an engine that read with a repeated START after that part's wake-up ACKed."

- record_id: WII-002
  kind: EXTERNAL
  topic_id: WII
  title: "The nunchuck's six-byte report, and the values measured on this part"
  status: VERIFIED
  verified_date: 2026-11-20
  statement: "With encryption disabled by the wake-up, a nunchuck returns six bytes at register 0x00: stick X, stick Y, then three accelerometer bytes, then a last byte whose bit 0 is Z and bit 1 is C, both active low. On the part fitted here the stick reads 0x7b (123) at rest on X and 0x83 (131) on Y, and travels to 0x18 (24) at full left, 0xdd (221) at full right, 0x21 (33) at full down and 0xe5 (229) at full up: about 98 counts each way on both axes. Y increases upward, the opposite of the mouse convention. Z and C were each confirmed held, not tapped."
  consequence: "ports/bl616/tang_wiipad.c learns the center from the first resting sample after a wake-up, refuses a center outside 88 to 168 so a held stick cannot become the zero, and hands the stick to the desktop's standard stick handling (ports/bl616/tang_pad_stick.c, BLE-023) with 98 counts from the center as full deflection: linear past a dead zone of about 9 counts, at most 48 counts a poll -- three cells on the 80x45 grid at 16 counts to a cell (tang_pad.h). Y is negated so a push away from the user moves the pointer up. Z is the mouse's left button and C the right, and C and Z held together are Home, the screen switch, with neither a button again until both are up; at the shell prompt the vertical axis becomes wheel detents, one per 140 ms, so the stick walks the shell's history as the Bluetooth mouse's wheel does. The accelerometer bytes are neither decoded nor used."
  sources:
    - "WiiBrew, Wiimote/Extension Controllers, Data format code (0x00 is the nunchuck's), fetched 2026-10-28"
    - "This board's console on 2026-10-28: thirty-two readings of tangi2c read 52 00 6 taken while each stick direction and each button was held (core-log entry 63)"
    - "This project's ports/bl616/tang_wiipad.c and ports/bl616/tang_pad.h"
  verification: "Measured on the board on 2026-10-28 (core-log entry 63) by holding one state per run of reads: center 7b 83, full left 18, full right dd, full down 21, full up e5, Z dropping bit 0 of byte 5 to 0, C dropping bit 1. The host test tools/tests/tb_nunchuck.c checks the decode and the mapping against these values, with checks for the dead zone, both directions of both axes, the Y inversion, the buttons and the console wheel gate. Revised 2026-11-20 (core-log entry 64): the squared response at up to 96 counts was replaced by the standard stick handling the 8BitDo defined, linear at up to 48, and C with Z became Home, covered by tools/tests/tb_wiipad.c; the nunchuck was an optional item of that cycle's board test, which the operator passed without naming it, so its new feel is not separately confirmed. Revised 2026-11-20 (core-log entry 65): the operator confirmed the nunchuck works on that firmware."

- record_id: WII-003
  kind: EXTERNAL
  topic_id: WII
  title: "A Classic Controller reports a different six-byte format, and is not a nunchuck"
  status: VERIFIED
  verified_date: 2026-11-21
  statement: "A Classic Controller identifies as 00 00 A4 20 01 01 in the six bytes at 0xFA (the Pro as 01 00 A4 20 01 01), with data format code 0x01 at 0xFE. Its default report, format 0x01, is six bytes: bits 5:0 of byte 0 are the left stick's X and bits 5:0 of byte 1 its Y, both 6-bit values, with the right stick's high bits in bits 7:6 of the same bytes; bytes 2 and 3 carry the right stick's low bits and the two analog triggers; bytes 4 and 5 are 15 buttons, active low, with d-pad up as bit 0 and d-pad left as bit 1 of byte 5. Format 0x02 is nine bytes with 10-bit sticks and 8-bit triggers; format 0x03 is eight bytes with 8-bit sticks and triggers, the shape this project's driver selects, and a genuine Classic supports all three. On the part fitted here, measured 2026-10-28: the left stick rests at 32/32 and travels to 5 left, 54 right, 58 up and 6 down; the right stick rests at 16/16 and travels to 4 and 28 on its X and 3 and 28 on its Y, its X growing to the right, and A is byte 5 bit 4 and B byte 5 bit 6, with L on byte 4 bit 5 and R on bit 1 whose digital click closes at about 29 of 31 on the analog trigger."
  consequence: "A nunchuck decoder applied to a Classic reads its centered stick (about 31) as hard over on both axes and its d-pad as Z and C, so ports/bl616/tang_wiipad.c reads the identity at 0xFA after each wake-up and chooses the packing from it, refusing a part it does not know. The driver puts the part in format 3 first (0x03 to 0xFE) because a third-party receiver sends nothing usable otherwise (WII-004). A genuine Classic in format 3 reports 8-bit sticks, measured on this board on 2026-11-20 at rest 128/128 left and 130/133 right, the left travelling 27 to 225 on X and 29 to 235 on Y and the right 36 to 232 and 33 to 233, Y growing upward on both as in format 1: about 100 counts each way, the nunchuck's travel. ports/bl616/tang_wiipad.c learns both centers from the first resting sample and hands both sticks to the standard stick handling (ports/bl616/tang_pad_stick.c, BLE-023) with 98 counts as full deflection and Y negated: on the desktop the left stick is the pointer and the right stick's vertical axis the wheel, at the prompt the left stick walks the history. The d-pad is always the arrow keys, R is a game's button with no desktop meaning, A and B are the left and right buttons, and X, Y, plus, minus and Home are Escape, Tab, Enter, F10 and the screen switch. The part is identified after every wake-up and re-identified every five seconds while it reports, so a controller swapped under power is picked up without a reboot. Where a game core holds the bus, the driver reads the Classic through that core instead (core-log entry 67): TinyNES sends its Wii controller 1's format-3 report bytes 0 to 3, 6 and 7 as response 0x21 every 20 ms while a Classic is present in link mode (TinyNES desk_link.sv, entry 58 there), fpga_frames.c keeps the newest with a count and never queues it, and tang_wiipad.c's core_poll() decodes it as this format-3 Classic and applies the same key map and sticks while a new one has come within TANG_WIIPAD_CORE_MS (150 ms), adopting the part afresh after a gap so a held button is not a press and the centers are learned again; Home is dropped from that sample because the core reports its tap as LB in the pad word, and the desk layer meanwhile takes only LB from that word (tang_wiipad_core_live), so the d-pad is not also the pad-word pointer."
  sources:
    - "`ports/bl616/tang_wiipad.c` (core_poll, tang_wiipad_core_live), `fpga_frames.c` (FPGA_RESP_WII, fpga_frames_wii), `tang_fpga_uart.c` (tang_fpga_wii_report), `tang_i2c.cpp` (tang_wiipad_hw_core_report), `tang_osd_desk.c` (desk_joypad); TinyNES `fpga/ae350_soc/wii_pads.sv` (pad0_report, pad0_valid) and `desk_link.sv` (0x21)"
    - "WiiBrew, Wiimote/Extension Controllers, Identification (the identity table) and Data format code (0x00 nunchuck, 0x01 Classic), fetched 2026-10-28"
    - "WiiBrew, Wiimote/Extension Controllers/Classic Controller, Data Format 0x01 (the bit table for the six bytes), fetched 2026-10-28"
    - "This board's console on 2026-11-20: `wiipad status` and two `wiipad trace` runs with each stick taken to its edges (core-log entry 64)"
  verification: "The format table is sourced; the format-1 values above were measured on this board on 2026-10-28 (core-log entry 64) with a genuine Classic Controller on the adapter: an identity read of 00 00 a4 20 01 01 at 0xFA, a rest report of a0 20 10 61 ff ff, and runs of reads holding each stick direction and each shoulder. The decode is checked against these bytes by tools/tests/tb_wiipad.c. Revised 2026-10-28 (core-log entry 65): the right stick's X sense was recorded the wrong way round from the bench bytes alone -- the use of the pointer established that the larger reading is a push to the right -- the pointer's buttons were moved from the L and R shoulders to A and B at the user's request, and the driver moved to format 3 after a third-party receiver proved to send a fixed block in format 1 (WII-004); a Classic in format 3 reads 84 86 86 86 00 00 ff ff at rest. Revised 2026-11-20 (core-log entry 64): the format-3 stick ranges above were measured with the official Classic Controller, the sticks are now read as the standard's, and the R-held d-pad pointer was removed; the operator passed the pointer, the wheel, the arrows with and without R, the buttons and the history at the prompt on firmware 0839523-dirty.cf58fb6. Revised 2026-11-21 (core-log entry 67): the read through a game core's 0x21 reports was added and host-tested (test_wiipad.sh 153 checks, test_frames.sh 40, test_osd_desk.sh 151, ten mutations all caught) and installed as 606b98c-dirty.1f2522c with TinyNES's sender, where `wiipad status` still read the part on the desktop core's bus; it has not yet been tried over a running TinyNES game. Revised 2026-11-21 (core-log entry 68): the operator passed the wired Classic over a running TinyNES game on that firmware, reporting that it and the 8BitDo over Bluetooth work the same on TinyDesk and in TinyNES."

- record_id: WII-004
  kind: EXTERNAL
  topic_id: WII
  title: "A third-party receiver for the NES/SNES Classic sends nothing usable until the host selects data format 3"
  status: VERIFIED
  verified_date: 2026-11-20
  statement: "An 8BitDo receiver for the NES/SNES Classic controller ports answers at 0x52 and identifies as a Classic Controller (00 00 A4 20 01 01 at 0xFA), but in data format 1 it returns a fixed block, 84 86 86 86 00 00, that does not change while a paired pad is used: decoded as format 1 it reads as a permanently deflected stick with every button pressed. After the host writes 0x03 to 0xFE and reads the eight bytes of format 3, the same receiver reports 84 86 86 86 00 00 ff ff at rest -- four centred 8-bit axes, triggers at zero and buttons released -- and its report follows the pad: A drops byte 7 bit 4, B bit 6, X bit 3 and Y bit 5, and the rest of the format-3 button table holds too: byte 7 also carries ZL (bit 7) and ZR (bit 2) and the d-pad's left (bit 1) and up (bit 0), and byte 6 carries the d-pad's right (bit 7) and down (bit 6), L (bit 5), minus (bit 4), Home (bit 3), plus (bit 2) and R (bit 1), all active low with bit 0 tied high. The NES/SNES Classic Mini selects format 3 the same way. The receiver presents the pad as a digital Classic: an SN30 Pro's two analog sticks move the d-pad bits and leave the four axis bytes at their resting values, so a pad with sticks arrives here as a pad without them, which the user's own research into the receiver confirms -- it does not support the analog sticks at all."
  consequence: "ports/bl616/tang_wiipad.c writes 0x03 to TANG_WIIPAD_REG_FORMAT when it adopts a Classic, reads eight bytes for that part, and accepts a Classic identity whose format byte is 0x01 or 0x03, so one path serves a genuine Classic and a receiver. A pad without analog sticks leaves the four axes at their resting values, so behind the receiver it has no pointer: the operator chose on 2026-11-20 not to fake one from the d-pad, which is always the arrow keys, and its buttons are the clicks and keys of the standard map (BLE-023). TinyNES's fpga/ae350_soc/wii_pads.sv has selected format 3 for every controller since it was written, which is why the receiver worked under the game cores and not under the desktop core's driver until now."
  sources:
    - "WiiBrew, Wiimote/Extension Controllers/Classic Controller, Data Format 0x03 (the eight-byte layout), fetched 2026-10-28"
    - "TinyNES's fpga/ae350_soc/wii_pads.sv: the wake-up, the 0x03 write to 0xFE and the packing of a format-3 report back into format 1's bytes"
    - "This board's console on 2026-10-28: the receiver's identity, its frozen format-1 block, and the format-3 report with each button held (core-log entry 65)"
  verification: "Measured on this board on 2026-10-28 with the receiver on the Adafruit adapter and an 8BitDo SN30 paired to it: 84 86 86 86 00 00 was returned across a dozen reads and a replug with no pad input reflected; tangi2c write 52 FE 03 was accepted (the identity then read 00 00 A4 20 03 01) and 84 86 86 86 00 00 ff ff followed, with ef, bf, f7 and df appearing as A, B, X and Y were held. The remaining button bits (ZL, ZR, plus, minus, Home, L, R and the d-pad) are the sourced format-3 table and were not each held on this board. The stick extremes in format 3 could not be measured: a run with only the left stick moved changed the d-pad bits and left every axis byte at 132/134, which is the receiver mapping the stick to the d-pad rather than reporting it. The driver therefore uses the nunchuck's 8-bit dead zone and full scale for a Classic until a genuine one has been measured in format 3. Revised 2026-11-20 (core-log entry 64): the R-held d-pad pointer that served this receiver was removed with the move to the standard map, so the receiver now has no pointer, by the operator's decision."

- record_id: KIWI-001
  kind: EXTERNAL
  topic_id: KIWI
  title: "A ZIM archive keeps its data in compressed clusters of about a megabyte, too large a window for this board"
  status: VERIFIED
  verified_date: 2026-10-28
  statement: "openZIM's format document defines an 80-byte header holding the magic number 72173914, the major and minor version, a UUID, the entry and cluster counts, the positions of the path pointer, title pointer, cluster pointer and MIME list tables, the main page and layout page indexes and the checksum position, followed by the MIME list of NUL-terminated strings ended by an empty string. A path pointer and a cluster pointer are each 8 bytes; a directory entry is MIME type (u16), parameter length (u8), namespace (u8) and revision (u32), then for content a cluster number (u32) and a blob number (u32) or, when revision is 0xFFFFFFFF, the redirect's index instead, followed by the URL and the title as NUL-terminated strings. Namespace C holds content, M metadata and W well-known entries. Content lives in clusters whose first byte carries the compression in its low four bits -- 1 none, 4 XZ/LZMA2, 5 Zstandard, with 2 and 3 retired -- and a fifth bit that widens the blob offsets from 4 to 8 bytes, followed by one offset per blob plus a final end offset; the document states clusters are typically about 1 MB, and the offsets are measured from the first byte after the info byte. The last 16 bytes of the file are an MD5 of everything before them."
  consequence: "Unpacking one cluster needs its whole back-reference window resident, and Zstandard cannot decode a frame with truncated history, so a native reader would need about 1 MB against this board's 320 KB of OCRAM with no PSRAM (BL6-002) and a largest free heap block under 70 KB (core-log entry 52). TinyKiwix therefore reads a pack that tools/make_wiki_pack.py converts on a host and never opens a .zim; the converter implements exactly this subset, including the offset base and compression codes 1, 4 and 5."
  sources:
    - "openZIM, ZIM file format, https://wiki.openzim.org/wiki/ZIM_file_format, fetched 2026-10-28 (header field table, directory entries, cluster information byte, namespaces, checksum)"
  verification: "Implemented and exercised on 2026-10-28 by tools/make_wiki_pack.py against wikipedia_en_100_2026-08 (9,337 entries, 113 clusters) and wikipedia_en-simple_all_nopic_2026-09 (405,539 entries, 4,676 clusters), both read as format 6.3 with Zstandard clusters. The offset base was pinned by the invariant that the first cluster offset equals the offset table's own size, after an off-by-one in it produced shifted text. The XZ path (compression 4) is implemented from the document and untested, no such archive being at hand."

- record_id: KIWI-002
  kind: EXTERNAL
  topic_id: KIWI
  title: "libzim stores most redirects as small HTML pages carrying a meta refresh, not as redirect entries"
  status: VERIFIED
  verified_date: 2026-10-28
  statement: "Published Kiwix archives carry MediaWiki redirects in two shapes: directory entries with revision 0xFFFFFFFF, and, far more often, ordinary text/html content whose body is a few hundred bytes of `<meta http-equiv=\"refresh\" content=\"0;URL='./Target#Anchor'\">` followed by an anchor. In wikipedia_en_100_2026-08, 1,221 of 1,323 HTML entries were such pages against 102 real articles -- the trim named 'top 100' is 102 articles plus its redirects -- and the simple-English archive produced 4,732 redirect titles that resolved to an article in the same pack."
  consequence: "The converter reads the refresh target out of the page, indexes the redirect's own title against the target, and after both streams are sorted re-points it at the target's (chunk, offset, length), so '50 states' opens the 'List of states and territories of the United States' text without storing it again. A redirect whose target is absent from the pack is dropped rather than left dangling. A pack built from a trim with many redirects is therefore mostly alias names, which is what the simple-English pack shows: 289,768 index records against 285,036 article bodies."
  sources:
    - "This machine, 2026-10-28: the raw blobs of wikipedia_en_100_2026-08 read through tools/make_wiki_pack.py"
    - "The counts above, taken from the same two archives during the conversion"
  verification: "Observed on 2026-10-28: the page for '50 states' is 284 bytes and its body is the meta refresh to ./List_of_states_and_territories_of_the_United_States#States, and 'Yucatan jaguar' is the same shape pointing at ./Jaguar#Taxonomic_history. The 1,221 and 102 counts come from scanning every HTML entry of that archive for the refresh marker; the 4,732 from the conversion of the simple-English archive, where the join found each target."

- record_id: KIWI-003
  kind: EXTERNAL
  topic_id: KIWI
  title: "Kiwix publishes Wikipedia in maxi, nopic, mini and top-N trims from 283 MB to 119 GB"
  status: SOURCED
  verified_date: 2026-10-28
  statement: "Kiwix's download listing for English Wikipedia on 2026-10-28: wikipedia_en_all_maxi 119 GB and 115 GB (2026-08, 2026-02), wikipedia_en_all_nopic 49 GB and 48 GB (2026-06, 2026-03), wikipedia_en_all_mini 13 GB and 12 GB, wikipedia_en_top1m_nopic 16 GB, wikipedia_en_top_nopic 2.6 GB and 2.1 GB, wikipedia_en_top_mini 283 MB and 316 MB, wikipedia_en_100 318 MB, and the separate simple-English set wikipedia_en-simple_all_nopic 1.0 GB, all_mini 506 MB and all_maxi 2.9 GB. 'Nopic' strips the images, 'mini' keeps only article introductions, and 'maxi' keeps images."
  consequence: "A nopic archive is the right source for this reader: images cannot be shown on an 80x45 character display anyway. The measured conversion of the 1.09 GB simple-English archive produced a 545 MB pack for 289,768 records, about 1,880 bytes an article, so the 49 GB English nopic archive is expected to land near 24 GB of text -- inside this card's 118 GB free, but needing about 75 GB of scratch on the host for the archive and its output, and several hours of conversion."
  sources:
    - "https://download.kiwix.org/zim/wikipedia/, directory listing fetched 2026-10-28"
  verification: "The sizes are the listing's own, read on 2026-10-28; the 49 GB English figure is the case the user wants and has not been converted. The conversion ratio is measured, not assumed: 1,094,936,257 bytes of archive became 544,372,949 bytes of text plus a 23 MB index in the cycle recorded as core-log entry 67, and the same run's checksum was verified against the archive's own MD5 before conversion. Extrapolating a ratio across wikis of very different article length is a lead, not a fact."

- record_id: KIWI-004
  kind: EXTERNAL
  topic_id: KIWI
  title: "FAT32 caps a file at 4 GiB, so a pack is a set of wiki.NNN chunks rather than one file"
  status: VERIFIED
  verified_date: 2026-10-28
  statement: "The card is one vfat volume of 120 GB. FAT32 permits at most 4 GiB in a single file, whatever the volume size, and a directory is limited to 65,534 entries."
  consequence: "tools/make_wiki_pack.py writes article bodies into wiki.000, wiki.001 and so on, cutting at 3 GiB (--chunk-bytes) with every article wholly inside one chunk, and records (chunk, offset, length, lines) in a fixed 80-byte index record. One file per article was rejected: a 7-million-article wiki would exceed the directory limit and consume a 4 KiB cluster per article in slack. The index stays a single file -- 560 MB at 7 million records -- and the reader opens only the chunk a record names."
  sources:
    - "This card, read as /dev/sdc1 on 2026-10-28: 120G, vfat"
    - "Microsoft's FAT32 specification for the 4 GiB file-size limit"
  verification: "The volume and its limit are facts of this card. The split is implemented and exercised only at one chunk: every pack built so far fits in wiki.000, so a record naming wiki.001 has not yet been produced or read on the board, and is the first thing a 49 GB pack would have to prove."

- record_id: KIWI-005
  kind: EXTERNAL
  topic_id: KIWI
  title: "Kiwix's Gutenberg archives hold each book as HTML beside an EPUB and a cover page inside a 206 GB application"
  status: VERIFIED
  verified_date: 2026-10-28
  statement: "The English Project Gutenberg archive is far larger than a text corpus: gutenberg_en_all_2025-11.zim is 206 GB and the 2023-08 edition 72 GB, while the catalogue counts 80,656 books in it and 290,194 across 103 Gutenberg ZIMs in all languages, the rest being cut by Library of Congress class. Inside, each book is three entries in one web application: the full text as a text/html entry, an application/epub+zip file, and a cover page that is also text/html; the application itself contributes hundreds of kilobytes of JavaScript, a dozen fonts and stylesheets, and whatever scans, audio or video make up the bulk of the 206 GB. Measured on gutenberg_ale_all_2025-09.zim, five books in 2,092,566 bytes: the dictionary's text entry is 32,355 bytes of HTML rendering to 19,907 bytes of ASCII ending 'End of Project Gutenberg's Alaska Indian Dictionary', its cover entry is 32,108 bytes of HTML rendering to 374 bytes of navigation, and its EPUB is 85,943 bytes."
  consequence: "The converter can read Gutenberg books, because the text is text/html, but three things must change for it: the cover entries carry their book's title with a _cover suffix in the URL and would otherwise become near-duplicate index rows, the 256 KB article cap cuts a novel of 300 to 700 KB mid-chapter, and the pack would be 25 to 40 GB of text rather than the archive's 206 GB of media. The user chose to make Gutenberg its own application rather than widen this reader, so none of it is implemented."
  sources:
    - "https://download.kiwix.org/zim/gutenberg/, directory listing fetched 2026-10-28"
    - "https://library.kiwix.org/catalog/v2/entries?q=gutenberg, fetched 2026-10-28 (articleCount and mediaCount per ZIM)"
    - "gutenberg_ale_all_2025-09.zim, 2,092,566 bytes, downloaded and read on 2026-10-28"
  verification: "Read on 2026-10-28: the archive's own entries were enumerated by MIME type and size, and the book's text entry was rendered with tools/make_wiki_pack.py to confirm it holds the whole work rather than a landing page. The 80,656 and 290,194 counts are the Kiwix catalogue's articleCount fields; the 206 GB and 72 GB are the directory listing's sizes for the two English editions. The per-book average that follows from 206 GB over 80,656 books, 2.6 MB, is mostly media and is not text."

- record_id: KIWI-006
  kind: EXTERNAL
  topic_id: KIWI
  title: "zimgit, PhET and TED archives are applications, not article text"
  status: VERIFIED
  verified_date: 2026-10-28
  statement: "Some Kiwix collections package an offline web application rather than prose. The two zimgit packs inspected are typical: zimgit-water_en_2024-08.zim (20,924,451 bytes, 'Water Treatment Library', 'Resources about water collection and purification', tagged preppers) and zimgit-knots_en_2024-08.zim ('A Library of Knots') each contain 366 image/svg entries, 212 JavaScript, 167 JSON, 15 WebAssembly, 17 text/plain, 9 CSS and 7 to 11 PDFs, and exactly two text/html entries, named home and home.html, both with empty titles. Their content is rendered by the application at runtime from the JSON, WASM and PDFs."
  consequence: "No article text reaches TinyKiwix from these packs: a converted zimgit pack would be two rows titled from their URLs and nothing to read. The same reasoning excludes PhET (interactive simulations) and TED (video), which is why the Library is for article corpora -- the Wikimedia projects, Stack Exchange, iFixit and similar -- and not for whatever Kiwix publishes."
  sources:
    - "zimgit-water_en_2024-08.zim, 20,924,451 bytes, and zimgit-knots_en_2024-08.zim, downloaded from download.kiwix.org and read on 2026-10-28"
    - "https://download.kiwix.org/zim/other/, directory listing fetched 2026-10-28"
  verification: "Both archives were downloaded on 2026-10-28 and their entries counted by MIME type with tools/make_wiki_pack.py's reader; the two HTML entries were listed with their URLs and titles. The PhET and TED statements are the catalogue's own descriptions and the presence of video and simulation content in their ZIMs, not a read of those archives."

```

---

## 6. Record template

```yaml
- record_id: <TOPIC>-<NNN>
  kind: DEVICE | BOARD | SOC | USB | FLASH | PROTOCOL | EXTERNAL | TOOLCHAIN
  topic_id: <TOPIC>
  title: "Short noun phrase"
  status: VERIFIED | SOURCED | INFERRED
  verified_date: YYYY-MM-DD
  statement: "What the source says, with exact values and units"
  consequence: "What it means for this project, or where it is implemented"
  sources:
    - "Document or repository, revision/commit/path/symbol, URL"
  verification: "How and when it was confirmed, or why it is not yet confirmed; then any 'Revised <date> (core-log entry N): ...' notes"
```

---

## 7. Maintenance boundary

- Keep external facts, their sources, and their verification status here.
- Board faces shared with another project are cited, not copied. The PMOD socket pins, the seating rule and the personality registry live in Tang-Phosphor's `.ai/core-reference.md` beside the constraint file and the RTL that implement them; this file records only the part that bounds this firmware, so the same board does not acquire two sources that can drift.
- The exception is a project being archived. Tang-PSX is backed up and kept, but stops being a live source, so the records that bear on this firmware were copied here as PSX-001 through PSX-006. Copying is for reach, not for preservation: nothing is lost when that project is archived, but its reference stops being the thing anyone consults day to day.
- Keep build results, failures, rationale, and chronology in `core-log.md`; cite a log entry number in `verification` instead of repeating it.
- Do not add speculative records for topics that have not been looked up. An unanswered question stays out of this file until a source answers it.
- Keep this file current rather than historical: when a record's source is replaced by a newer document or tool version, or its fact changes, revise the record in place and let git and `core-log.md` carry the history (section 1).
- A `core-syntax.md` audit is required whenever this file changes, per `.ai/core.md`.

```yaml
last_reviewed: 2026-12-23
```

---

## 8. Retired record ids

These ids are no longer records. Each one's facts that are still true were carried into the record named, so code, documents and log entries that cite a retired id should be read as citing that record. The summary is what the retired record said, kept so an old citation can be understood; it is not current fact. The full text is in git history.

| Retired id | Now in | What it said |
|---|---|---|
| DEV-003 | DEV-006 | Recorded the FPGA as unconfigured at power-up, which held only because tangload always replaced what was there before it was seen |
| PMOD-003 | PMOD-004 | Recorded the socket control register as 0x10, which is the bring-up core's map only |
| PMOD-005 | PMOD-006 | Tang-Phosphor's merged core adds personality 5, I2S2 stereo PCM playback; TinyTang parses /tinytang.ini (tang_ini.c) and sends it to a core with ID 0x50 at ABI 1.8 or later after every tangload, accepting none, oledrgb, encoder, i2s2, vga_j1 and vga_j2, refusing per the contract and warning about unknown keys; flip is applied as declared, with no flip-safety check yet; on the board only through host tests so far |
| PMOD-007 | BRD-011 | The desktop core's I2C personality (6) drove SCL on socket pins 3 and 9 and SDA on pins 4 and 10 as open-drain with no FPGA pull-up; an Adafruit DS3231 answered at 0x68 on PMOD0 at 0x0160 and PMOD1 at 0x0610 while a Pmod RTCC, which has no pull-ups, scanned 112 devices; personality 7 (i2c_uart) added a UART on pins 8/9/10 for the RYLR998 (PMOD-008); both were removed at desktop ABI 1.5, the bus moving to USB-A |
| FLS-001 | FLS-002 | Recorded the application slot as at most 0x80000 bytes with staging at 0x100000, a limit Tang-Control chose rather than one the flash or the vendor loader imposes |
| TDSH-001 | TDSH-004 | Recorded TinyDesk Shell v0.1.3 at 232a39f and its scripting language |
| TDSH-003 | TDSH-004 | TinyDesk Shell v0.1.4 at 3b7d7f8, the same language as v0.1.3; its terminal interface adds optional columns() and read_byte_timeout(), and without either the line editor assumes 80 columns |
| TDSH-006 | TDSH-008 | Each tdsh run clones a 19,096 B session (97% the 64-entry variable table) into a 19,352 B job and asks for a 32 KB stack; with the desktop open only ~7.7 KB lies outside the 40.5 KB largest block, so a script's own small allocations are refused and it returns silently (upstream issue #2) |
| TDSH-007 | TDSH-008 | TinyTang's first smaller configuration used 32 variables, 32-byte names, 128-byte values and a 16 KB stack, bringing its session to 5,752 B |
| TDESK-001 | TDESK-013 | Recorded TinyDesk's four-function port surface and its shell pin at 232a39f |
| TDESK-010 | TDESK-011 | Called the Files app's delete dialog a possible TinyDesk bug and suspected it of removing /scripts/boot.tdsh, which the user had deleted themselves |
| TDESK-012 | TDESK-013 | TinyDesk v0.1.4 at f4c1d29 pins the shell at 3b7d7f8, the same as this project; td_hal_t is unchanged, and the Terminal passes its window width to the backend's start() and resize() for the shell bridge to hand to the line editor |
| PROV-002 | PROV-005 | Recorded the licence and notice files when they landed, at which point the project licence was Apache-2.0 |
| PROV-004 | PROV-005 | TinyTang's own code is MIT, in LICENSE; the single exception is ports/bl616/tang_jtag_programmer.c, which stays Apache-2.0 as nand2mario's file with its text at LICENSES/Apache-2.0.txt and a note added to its header. Apache-2.0 was never required - it is permissive, and there is no copyleft in the tree |
| BLE-013 | BLE-014 | Starting the Bluetooth stack takes 15,828 B of heap (84,120 free before, 68,292 after, of 127,248) on top of BLE-002's static cost; a connection costs about 700 B, and free heap returns to the same figure after each reconnect |
| TOOL-008 | TOOL-016 | Linked out of the SDK, each under its own licence rather than the SDK's: FreeRTOS V10.4.6 (MIT, (C) 2021 Amazon.com) via CONFIG_FREERTOS, CherryUSB (Apache-2.0) for the CDC console and its FreeRTOS OSAL, and FatFs R0.15 w/patch3 (ChaN, source-redistribution condition only); LVGL, TJpgDec, mbedTLS, littlefs and the codecs are not linked |
| TOOL-009 | TOOL-011 | Recorded the console's input as exclusive and the guard as looking for the desktop's markers, which stopped working once the desktop's drawing left USB (USB-007): tangput feeds the same CDC byte stream the desktop reads its typed input from, so a transfer is safe only while the console is at a shell prompt, and the desktop holding it turns a file into keystrokes; tools/tinytang_put.py's require_shell() guard checks for the desktop's markers ([Start], Terminal - tdsh, or the alternate-screen sequence) before sending |

- record_id: GBA-001
  kind: TOOLCHAIN
  topic_id: GBA
  title: "`gbaload` streams a GBA cartridge from the card over the core's frame protocol"
  status: VERIFIED
  verified_date: 2026-11-14
  statement: "TinyGBA had no card loader: `tang_fpga_uart.c` carried `nesload` and `snesload` and nothing for the GBA core, so a GBA cartridge could only be pushed from a host over `fpgapipe`. `gbaload <path>` closes that gap and is modelled on `cmd_nesload`, because both cores are nand2mario's and `iosys_bl616.v`'s command table is the same in each: it sends `FPGA_CMD_SET_LOAD` (0x06) with 1 to hold the core in reset, `FPGA_CMD_ROM_DATA` (0x07) for cartridge bytes in 1024-byte chunks with `taskYIELD()` between chunks so the USB and console tasks keep running, then clears the OSD through `tang_osd_set(false)` so its idea of the overlay stays true, and finally sends 0x06 with 0 to start the cartridge. It refuses a file shorter than 0xC0 bytes, one without the fixed 0x96 at 0xB2, or one larger than the 32 MiB a GBA cartridge can be. The 1024-byte chunk is not arbitrary: a frame whose length high byte reaches 8 drops the core's receiver back to hunting for a magic byte. Measured on the board 2026-11-14: an 8 MiB cartridge loads in about 43 seconds and a 16 MiB one in about 85, at 2 Mbaud, and eleven retail cartridges ran from it. Before this, the host-side `fpgapipe` path failed every time at about 5.7 MB on an 8 MiB image, because `cmd_fpgapipe` aborts when UART1's FIFO stays full for 100 ms and a sustained 192 KB/s stream against a 200 KB/s core trips that on any hiccup."
  consequence: "A GBA cartridge now loads the way every other cartridge on this card loads -- from the SD, with no host in the loop -- which is the shape TinyNES, TinySNES, TinyGBC and TinyPhosphor already had. This also fixes a trap that cost real time: a load that partially completes takes the BL616's USB console down with it, so the failure looks like a board fault rather than a transport limit, and the recovery is a power cycle. Do not reintroduce a host-side ROM stream for this core: `fpgapipe` is for passing a core's own protocol through, not for moving megabytes, and its 100 ms FIFO timeout makes a large transfer unreliable by construction."
  sources:
    - "`ports/bl616/tang_fpga_uart.c`: `cmd_gbaload`, the `s_gba_*` constants, and the `s_fpga_commands` entry"
    - "`ports/bl616/tang_fpga_link.h`: `FPGA_CMD_SET_LOAD` 0x06, `FPGA_CMD_ROM_DATA` 0x07, `FPGA_CMD_OVERLAY` 0x08"
    - "`ports/bl616/tang_fpga_uart.c`: `cmd_fpgapipe`'s `uart_write(up, n) != 0` abort, and `FPGA_ROM_CHUNK 1024`"
    - "Board console, 2026-11-14: `gbaload: 16777216 bytes in; the core is running` for an 8 MB and a 16 MB cartridge"
  verification: "Measured 2026-11-14 on the board: the command is in the shell's table, an 8 MiB cartridge loads in 43 seconds and a 16 MiB one in 85, and eleven retail cartridges booted from it. The `fpgapipe` limitation is recorded from five failed attempts at about 5.7 MB on one 8 MiB image, each of which dropped the CDC console."

- record_id: GBA-002
  kind: TOOLCHAIN
  topic_id: GBA
  title: "The core's save hardware must be configured from the cartridge's marker string, or a game that checks its save at boot stops"
  status: VERIFIED
  verified_date: 2026-11-14
  statement: "The GBA core takes `config_backup_type` from the first byte of its loader's configuration stage (`loading == 3`), and until 2026-11-14 no loader in either project had ever entered that stage, so the type stayed `BACKUP_NONE`. The consequence is not cosmetic: the core's `isreadonly` treats the cartridge save window at address regions 0xE and 0xF as read-only unless the type is flash or SRAM, so every write a game makes to its save is discarded, while the window still reads back so the game sees a save area that never changes. Pokemon Emerald stops on the BIOS handover's white field in exactly that state. `gbaload` now determines the type from the marker string that every GBA save library leaves in the image and sends the stage before releasing the core. The markers and the types they select are `FLASH1M_V` 2, `FLASH512_V` and `FLASH_V` 1, `SRAM_F_V` and `SRAM_V` 3, `EEPROM_V` 4; longer and more specific markers are matched first so `FLASH1M_V` cannot be taken for `FLASH_V`, and both SRAM spellings are needed because `SRAM_F_V` is the fast variant used by some titles. Detection runs during the stream rather than in a second pass, so a 16 MiB load costs nothing extra: each 1024-byte chunk is searched in full, and separately the ten-byte tail carried from the previous chunk is searched joined to the head of this one so a marker split across a read boundary is still found. Measured on the board 2026-11-14: `gbaload` prints `save hardware = flash1M` for Emerald and it boots with no manual step, `flash512K` for Mario Kart and Advance Wars, and `SRAM` for Metroid Fusion."
  consequence: "This is the difference between a cartridge booting and not booting for any game that checks its save early, and it applies to every cartridge, not only to the one that exposed it. Two rules follow. A marker scan must search the whole of each chunk: a first version looked only at a 20-byte window and missed Emerald's `FLASH1M_V` at offset 192 of its chunk, which produced `no save marker found` -- a symptom indistinguishable from the fault being fixed, so it reads as the fix having failed rather than as it not having run. And such a scan must be exercised against every real input before it is flashed: the corrected algorithm was simulated offline against thirteen cartridges and detected all thirteen, which cost seconds and needed no build, no flash and no power cycle. What this record does not claim: a save does not persist. The core writes the window but nothing reads it back to the card, so a save survives until the next load and no further, and EEPROM titles such as Mario Kart and Asterix & Obelix XXL take a different path inside the core (`gba_eeprom.sv`) from the SDRAM window this configuration protects."
  sources:
    - "`ports/bl616/tang_fpga_uart.c`: `s_gba_save_marks`, `gba_scan_saves()`, and the stage-3 write in `cmd_gbaload`"
    - "`fpga/gba/src/memory/gba_memory.sv` in the TinyGBA tree: the `3:` loader arm assigning `config_backup_type`, `isreadonly`'s 0xE/0xF rule, and `tosdram`'s window mapping"
    - "Board console, 2026-11-14: `save hardware = flash1M`, `flash512K` and `SRAM` for the cartridges named"
    - "Offline simulation of the exact chunked scan over thirteen GBA images: 13 of 13 detected"
  verification: "Measured 2026-11-14 on the board by A/B on one image: Pokemon Emerald stopped at the BIOS handover with the type unset and booted once stage 3 carried `FLASH1M`, with nothing else changed. The detection algorithm was separately simulated against thirteen cartridges before any build was flashed, and regression loads of two other save types reported the correct values."

- record_id: GBA-003
  kind: TOOLCHAIN
  topic_id: GBA
  title: "TinyGBA gets a desktop launcher: one load function shared with `gbaload`, and a Library page that boots a cartridge"
  status: VERIFIED
  verified_date: 2026-11-16
  statement: "TinyGBA had no desktop app, so booting a cartridge meant `tangload` and `gbaload` from a shell. It now has one, and the loading is shared rather than copied. `tang_gba_load()` is the body of `cmd_gbaload` lifted into a callable function with the same contract as `tang_snes_load()`: the shell command resolves a path and calls it, the desk app calls it directly, so the two cannot drift. Its implementation deliberately stays in `tang_fpga_uart.c` beside the save helpers it shares with `gbasave` rather than moving to its own file, because this load path is the one both projects have proved on hardware most often and relocating it would be risk without benefit; only the constants and the contract are in `tang_gba_load.h`, so the save-type numbers have one definition. Messages go through a small `gba_say()` that writes to both the console and a caller-supplied buffer, so the same line reaches a terminal and a window. `tinygba_app.cpp` is the Library page and nothing else: it browses `/root/media/gba`, folders first then `.gba` files, offers Launch, Up and Refresh on row 16 and a status line on row 17, in the window shape TinyNES, TinyGBC and TinySNES use so the four read alike. Launching programs `/sd/root/cores/console138k/tinygba.bin`, streams the cartridge, and records the overlay hidden before the core load so the desktop stays up until the FPGA is reconfigured under it; on failure it loads the desktop core back rather than leaving an empty machine. The operator confirmed on hardware that the app appears in the Start menu, opens its list, boots a cartridge, switches to the desktop with HOME and back, and then loaded a second title from the same window. The Input, Video and Audio pages were deliberately not built: TinyGBA implements no frame for a pad map, a video shape or a volume, so those pages would be controls that do nothing, and the Saves page -- which the proven save path would support -- is the natural next one."
  consequence: "Booting a GBA cartridge from the desktop works, and the arrangement that makes it maintainable is the shared load function rather than the app: the shell and the desktop now exercise one code path, so a fix to either is a fix to both. The page set is a deliberate subset rather than an omission, and the reason is recorded in the file so the next person adding a tab knows a missing core frame is what stands in the way. One limit: the app shows the last line of a load in its status row, so a failure is visible there, but the per-chunk progress still goes only to the console, which is hidden while a game runs."
  sources:
    - "`ports/bl616/tang_gba_load.h` -- the constants and the `tang_gba_load()` contract"
    - "`ports/bl616/tang_fpga_uart.c` -- `gba_say()`, `tang_gba_load()`, the `cmd_gbaload()` wrapper, and `gba_save_restore()` converted to the dual-output helper"
    - "`ports/bl616/tinygba_app.cpp` -- the Library page, its launch task and its tick"
    - "`ports/bl616/td_desktop_bl616.c` -- `td_tinygba_register()` declared and called beside the other apps"
    - "Firmware `build/build_out/tinytang_bl616.bin`, reported by the board as `tinytang 8abefad-dirty.032e2ad` after flashing and a relay power cycle"
    - "Records GBA-002 for the save-type configuration this load still performs, and TinyGBA's BRD-121 for the same result recorded from the core's side"
  verification: "Built with the board's own toolchain and SDK, flashed through `tinytang_flash.py`, and confirmed running by `platform`. `gbaload` from the shell was re-tested after the refactor and still reports `save hardware = SRAM`, `restoring 32768 bytes of SRAM`, `save restored` and `8388608 bytes in; the core is running`. The launcher was verified by the operator on the board: the app appears in the Start menu, launches a cartridge, switches to the desktop with HOME and back, and launched a second title. Not verified automatically: the app's own page has no test, and the tick-driven status line was seen only by the operator."

- record_id: GBA-004
  kind: TOOLCHAIN
  topic_id: GBA
  title: "TinyGBA's library launch ends a game on minus + HOME, saving first, and `pad` reads the core's pad word back"
  status: VERIFIED
  verified_date: 2026-11-17
  statement: "Three changes extend GBA-003's launcher. `tang_gba_save()` is the body of `cmd_gbasave` lifted into a callable function with the same contract as `tang_gba_load()`, reporting through `gba_say()`, so the shell and the app take one save path. `tinygba_app.cpp` starts a `play_task` once a launched cartridge is running; it polls the pad every 50 ms for `TANG_GBA_PAD_EXIT`, bit 15, which TinyGBA sets while HOME and SELECT (minus on a Classic Controller) are both held, then saves with `tang_gba_save()`, records the overlay shown, loads the desktop core and reports the outcome in the window's status line. The save is best-effort and the exit is not: a failed save still brings the desktop back. `pad [seconds]` prints the core's pad word every time it changes, with the set bits named. On firmware `fdebc90-dirty.c62e9ec` (sha256 `3be550199110daf297697b094fafc247d684a6f3969d5657cf7e437e1176ef70`) with TinyGBA's exit-chord core, `pad` showed minus alone as `0004`, a HOME tap as `0400` for 250 ms, and twelve chords in both press and release orders as `8004`, with no stray tap. A shell-launched game cannot be ended by the chord because nothing watches bit 15 there, and a HOME tap with the desk layer off is taken by `desk_watch_toggle()` as a request to bring TinyDesk up, which shows the shell over a game that keeps running -- the operator read that as the game exiting until switching back proved otherwise. Launched from the library after a power-up, the chord ended the game and restored the desktop in one to two seconds, the time the save takes before the core reload, and afterwards the console answered, `fpga` reported core 84, `crash` reported no record and no kept resets, and the SD was mounted."
  consequence: "The exit-and-save work entry 36 suspected and entry 37 left uncommitted runs on the board and is committed. What made it look broken was presentation, not logic: an exit that saves first is slower than one that does not, and a desk tap after a shell launch looks like an exit. Two limits are recorded. `pad` prints `ctrl-c stops early` but ctrl-c did not stop it on the board -- it ran to its full duration and held the console until then -- so the duration should be kept short. And the exit's SD write is the path TCL-064 records as having wedged the console, so a wedge there would show as an exit that never finishes."
  sources:
    - "`ports/bl616/tang_fpga_uart.c`: `tang_gba_save()`, the thin `cmd_gbasave()`, `cmd_pad()` and its command table row"
    - "`ports/bl616/tang_gba_load.h`: `TANG_GBA_PAD_EXIT` and the `tang_gba_save()` contract"
    - "`ports/bl616/tinygba_app.cpp`: `play_task()` and its start in `launch_task()`"
    - "`ports/bl616/tang_osd_desk.c`: `desk_watch_toggle()`, unchanged, which explains the tap after a shell launch"
    - "Board console 2026-11-17 06:31 to 06:59: `version`, timestamped `pad` runs, and `crash`, `fpga` and `tang` after the library exit"
    - "TinyGBA record BRD-122 for the same result from the core's side, and record GBA-003 for the launcher this extends"
  verification: "Measured on hardware 2026-11-17 with the operator at the controls: the pad word was read by the host over five `pad` runs, the operator confirmed that HOME swaps between the desktop and a running game and that the chord ends a library-launched game, and the board's health was read from its own console afterwards. The firmware is the tree entry 37 rebuilt as `c62e9ec`; its three sources were last modified at 20:23 on 2026-11-16, before that build. Not verified: a power cut immediately after a save-and-exit, the content of the save the exit wrote, and what the status line said."

- record_id: GBA-005
  kind: TOOLCHAIN
  topic_id: GBA
  title: "TinyGBA's window gets TinySNES's five tabs: a working Saves page fed by a stamped save log, and placeholder Input, Video and Audio pages"
  status: VERIFIED
  verified_date: 2026-11-17
  statement: "`tinygba_app.cpp` now builds TinySNES's tab row -- Library, Input, Video, Audio, Saves -- with the same page mechanism, a status label per page, and the Library unchanged. The Saves page shows, for the cartridge selected in the Library, its name, `<name>.gba.sav in <folder>` because a GBA save sits beside its cartridge, the `.sav` size against the size its save type holds with a warning when they differ, and the last save attempt from `/root/saves/last.log` through `td_saves_log.h`. A GBA cartridge has no header field for its save type, so `tang_gba_save_info()` scans the image for the same markers gbaload uses, with its own 4 KB buffer rather than the loader's `s_rom_chunk`, a first-letter filter before each comparison and a yield per read; the page runs it in a task of its own, says 'checking the cartridge' until it finishes, refuses to start one during a launch, and keeps the answer for the cartridge it was found for. `tang_gba_save()` now writes an `arm` line before the dump and a `finish` line after it -- verdict `written` or `failed`, CRC fields zero because nothing is read back -- through `tang_ae350_note`, which stamps them with the RTC-kept local time, so the page can say when a save was written; this covers the desk app's exit and the shell's `gbasave` alike. Input, Video and Audio are laid out as TinySNES's and hold placeholder values (the core's fixed Classic Controller map, the 3:2 picture with black side bars, a 100% volume and a mute) and every control there only says 'Placeholder: not connected to the core yet', because TinyGBA has no frame for a pad map, a picture shape or a volume. Firmware `eb7b5a3-dirty.7141e1c`, 711,472 bytes, sha256 `44caa0e4b2b8fff5d6dd1efc09d6da23f604c6651ad0666145bbe2fd6ce91fd1`, built with no warnings in the changed files, 46 of 46 host tests passing including a new `tb_saves_log.c` case for GBA paths with spaces, commas and parentheses and for one name being a suffix of another, installed with `tools/tinytang_flash.py` and booted by a relay power cycle. The operator confirmed the five tabs and the placeholder pages, and after a new save in The Legend of Zelda: The Minish Cap the Saves page showed its time; the log holds `arm` and `finish ... 8192 of 8192 bytes ... written` for that cartridge stamped 13:28:23-07:00."
  consequence: "Revised 2026-11-22: the Input page is no longer a placeholder; it sets the core's pad map (GBA-006). Video and Audio still are. Original text follows. The TinyGBA window now reads like the other consoles' and its Saves page answers what a player asks -- is there a save, is it the right size, when was it written -- with the time coming from the log because FatFS gives files no dates. The placeholder pages are the shape the real ones will take once the core grows the frames behind them, and they say so rather than appearing to save. The board's DS3231 had lost its time (oscillator-stop flag set, 2000-01-01) and `/tinydesk_tz` was absent, so the RTC was set to UTC with `tangi2c rtc set` and the zone written as `-25200` for America/Phoenix before this was tested; a save log stamp is only as good as that clock."
  sources:
    - "`ports/bl616/tinygba_app.cpp`: the tab row, `page_add`, `page_say`, `show_tab`, the placeholder pages, `scan_task` and `saves_show`"
    - "`ports/bl616/tang_fpga_uart.c`: `tang_gba_save_info`, `tang_gba_save_bytes`, `tang_gba_save_type_name`, `gba_log_arm`, `gba_log_finish` and their calls in `tang_gba_save`; `ports/bl616/tang_gba_load.h`"
    - "`ports/bl616/tinysnes_app.cpp`, whose tabs and Saves page this follows; `ports/bl616/td_saves_log.h` for the log's line shapes"
    - "`tools/tests/tb_saves_log.c` `test_gba`; `tools/tests/run_all.sh` 46 of 46"
    - "Board 2026-11-17: `version` reporting `eb7b5a3-dirty.7141e1c`, `tangi2c rtc` before and after the set, and `/root/saves/last.log` fetched with `tangget`"
    - "Records GBA-003 and GBA-004 for the launcher and the exit this extends"
  verification: "Built, host-tested, flashed and power-cycled on 2026-11-17, and accepted by the operator from the window on the board. The log lines were read back from the card. Not verified: the scan's time on the largest cartridges, and the `failed` verdict, which no run has produced."

- record_id: GBA-006
  kind: TOOLCHAIN
  topic_id: GBA
  title: "TinyGBA's Input page sets the core's pad map: /tinygba.ini's [input], sent as frame 0x1A at every launch"
  status: VERIFIED
  verified_date: 2026-11-22
  statement: "`ports/bl616/tang_gba_ini.c` reads and writes `/tinygba.ini`, whose `[input]` holds one line per controller button -- `a`, `b`, `x`, `y`, `l`, `r`, `zl`, `zr`, `plus`, `minus`, `up`, `down`, `left`, `right` -- naming the GBA key it presses (`a`, `b`, `l`, `r`, `start`, `select`, `up`, `down`, `left`, `right`) or `none`, through `tang_settings_walk` and the temporary-and-rename save TinySNES's file uses. The map runs from controller button to key, the other way round from `/tinysnes.ini`, because the standard map puts two buttons on one key -- X with A, Y with B, ZL with L, ZR with R -- which a key-to-button map cannot say. Its defaults are that standard map, and `tang_gba_map_word()` packs it as fourteen nibbles, source i in bits 4i+3..4i and anything that is not a key as `f`, so the default word is `0x98765432321010`, the TinyGBA core's `PAD_MAP_DEFAULT`. `tang_gba_load()` in `ports/bl616/tang_fpga_uart.c` reads the file and sends the map as frame 0x1A, seven bytes with source 13's nibble first, before `SET_LOAD 1`; a failure is said and not fatal. `ports/bl616/tinygba_app.cpp`'s Input page lists the fourteen buttons with the key each presses, steps a row through the ten keys and `none` on a double-click or Enter, marks an unsaved map with a star, and has Restore defaults and Save; the Player button is gone because the GBA has one player, and a note says HOME and minus with HOME work whatever the map says, which the core guarantees."
  consequence: "A player can rebind the GBA's keys from the desktop, and an absent file, or a core from before the map, plays the standard map. `tools/tests/test_gba_ini.sh` holds the defaults to the core's reset word, `l` against `left`, `none`, a corrupt entry sent as none, the frame's byte order and a save round trip; `tools/tests/test_tang_fpga_uart.sh` links the module into the loader. The core side is TinyGBA record BRD-127."
  sources:
    - "`ports/bl616/tang_gba_ini.h`, `ports/bl616/tang_gba_ini.c`; `ports/bl616/tinygba_app.cpp`: `input_item`, `on_input_row`, `on_restore`, `on_input_save`, `input_load`; `ports/bl616/tang_fpga_uart.c`: `GBA_PAD_MAP` and its send in `tang_gba_load()`"
    - "`tools/tests/tb_gba_ini.c`, 32 checks; `tools/tests/run_all.sh --quick` 48 of 48"
    - "TinyGBA `fpga/gba/src/iosys/iosys_bl616.v` `PAD_MAP_DEFAULT` and `fpga/gba/src/peripherals/tinygba_pads.sv`, record BRD-127"
    - "Records GBA-005 for the placeholder this replaces and the TinySNES map it follows"
  verification: "Built, host-tested, flashed as firmware sha256 `54bf7cf163dbb8eb2c356f94cbe84180dcc290d139575e18078bc91bae69c9b5` and power-cycled on 2026-11-22 with TinyGBA's `build/map_s5` core on the card, and accepted by the operator, who changed and saved the map, played with it on the wired controller and the 8BitDo, checked the HOME gestures and restored the defaults."

- record_id: TDESK-018
  kind: TOOLCHAIN
  topic_id: TDESK
  title: "TinyDesk 0.5.2 and TinyDesk Shell 0.5.1 run on the BL616, and desktop ABI 1.7 gives the desk layer block glyphs so pictures and window furniture draw as intended"
  status: VERIFIED
  verified_date: 2026-11-17
  statement: "`third_party/tinydesk` moved from v0.1.5 to v0.5.2 (`c6ceffc`, 100 commits) and `third_party/tinydesk-shell` from v0.1.6 to v0.5.1 (`53e8681`, the shell 0.5.2 pins for itself). Of the four carried TinyDesk patches, `0001-settings-bluetooth-button` and `0004-start-menu-exit` were retired because upstream made the same changes (its Settings Bluetooth button, adopted from TinyTang's window in tinydesk issue #7, and `501b83a` for the start menu with a full registry); `0002-cartridge-is-not-text` applies unchanged and `0003-slider-widget` was regenerated to also record `td_slider` in upstream's API snapshot `api/tinydesk.api`, so upstream's own `api_stable` check passes on the patched tree. The port needed three changes: `tang_bt_ops.h` now takes `td_bt_*` from upstream's `td_sysinfo.h`, which adopted TinyTang's Bluetooth interface with the limits renamed `TD_BT_*`; the TinyDesk app list in `CMakeLists.txt` gained the nine files 0.5's desktop, Files, Editor and session call into, plus the Image Viewer; and `td_apps_register_all` registers the Image Viewer and the Recycle Bin. Network, Store, MQTT, Modbus, Displays, Remote and Python windows stay out, having no BL616 backing. The desk layer's font is ASCII and TinyDesk's ASCII fallback turns half blocks and quadrants into '#', so the desktop core's `fpga/desktop/font.vh` now carries 23 glyphs -- upper, lower, left and right halves, full block, three shades, all ten quadrant shapes, four pointers and a square -- in slots 0x01-0x17, which were blank control codes, leaving the 7-bit cell unchanged, and the core reports desktop ABI 1.7 at register 4. `tang_core_load` asks only a core loaded from `.../tinytang.bin` for its ABI, through the new `tang_fpga_desktop_abi`, and turns the mapping on at 1.7 or later; game cores, whose desk-layer fonts lack the glyphs, and older desktop cores keep the fallback, and a change of mapping invalidates the mirror's shadow so the grid repaints. Firmware `e1df16a-dirty.86c746c`, sha256 `a13ab92f0207037f88f3d8013389e06cfb9084333416950ac4e2bf0dfc79315f`, 46 of 46 host tests; desktop core seed 3 of eight that all passed, `tinytang.bin` sha256 `ee07082bf4e51b624d6adf6ca2facea74d5b9b4b348da1e563d93b84261ee114`. On the board after a relay power-up: the shell reports TinyDesk Shell 0.5.1, `fpgar 4` reads `0x00010007`, `crash` shows no record, and the heap is 84,076 bytes free of 117,800 with a largest block of 29,504, against 102,364 of 136,088 and 41,036 before, the 17 KB of static RAM the new code adds. The operator accepted it and played a GBA game through the TinyGBA launcher afterwards."
  consequence: "TinyTang is current with upstream, whose API is frozen for 1.0 (STABILITY.md), so later upgrades should be mostly a pin move. Pictures and TinyDesk's scrollbars and pointers now draw as upstream intends on the desktop core; over a game core they still fall back to ASCII until that core's desk font gains the same slots, which is a per-core FPGA change. The heap is the cost: about 18 KB less free and a largest block 11.5 KB smaller, which matters for anything that allocates large -- the Image Viewer's decode, the Editor, a Bluetooth stack start -- and should be watched as features are added. Two test changes came with this: `test_script_limits` and `test_tinydesk_patches` now judge build diagnostics against unmodified upstream at the same commit, because 0.5.2's own `tests/test_task_snapshot.c` clips a name on purpose and GCC warns, and `test_osd_desk` checks that the firmware's slot table and `font.vh` name the same code point for every slot."
  sources:
    - "`third_party/tinydesk` at `c6ceffc` and `third_party/tinydesk-shell` at `53e8681`; `third_party/patches/tinydesk/`, `scripts/apply-tinydesk-patches.sh`, `THIRD_PARTY.md`"
    - "`ports/bl616/tang_bt_ops.h`, `td_desktop_bl616.c`, `tang_osd_desk.c`/`.h`, `tang_fpga_uart.c`, `tang_fpga_link.h`, `tdsh_tang_flash.c`; `CMakeLists.txt`"
    - "`fpga/desktop/font.vh` slots 0x01-0x17 and `fpga/desktop/desktop_regs.sv` register 4"
    - "`build/desk17-s1` to `-s8` gate logs and `build/desk17-s3/out/provenance.txt`; `BUILDING.md`"
    - "`tools/tests/run_all.sh` 46 of 46, including `tb_osd_desk.c`, `tb_tang_flash.c` and `tb_desktop_uart.sv` changes"
    - "Board 2026-11-17: `version`, `crash`, `fpga`, `fpgar 4`; the earlier card desktop core kept at `/run/media/vash/GIT/tinytang-scratch/desktop-core-backup-2026-11-17/`"
  verification: "Built, host-tested, flashed, deployed and power-cycled on 2026-11-17, and accepted by the operator on the board, including a GBA game launched and played afterwards. Not verified in detail: the sign-in and account features 0.5 adds, the Recycle Bin, and the Image Viewer on large pictures against the reduced heap; the operator will test further as work continues."

- record_id: TDESK-019
  kind: TOOLCHAIN
  topic_id: TDESK
  title: "Desktop ABI 1.8 adds a 640x360 RGB565 pixel plane, and the Reader app draws pictures on it at full plane resolution"
  status: VERIFIED
  verified_date: 2026-11-17
  statement: "TinyDesk's Image Viewer draws with block characters, which on this board's 80x45 grid gives a page about 60x82 picture pixels and unreadable text; a PC simulation showed body text readable only at 8x zoom with three or four words a line. Escapement's watch port showed the model to follow -- an app that owns the screen blits into the panel's framebuffer -- and the BL616 can do the same once the desktop core has a framebuffer. `fpga/desktop/pixplane.sv` is a 640x360 RGB565 store (3.6 Mbit, 228 block RAMs) written on the link clock and read on the pixel clock four pixels ahead of the raster with `textdisp_wide`'s look-ahead, so the two layers are interchangeable; `desktop_hdmi` shows the plane instead of the text layer while it is on. `desktop_link` decodes 0x18 x y (the write cursor, y*512+y*128+x, parked past the end when y is 512 or more, saturating rather than wrapping), 0x19 (RGB565 pixels, high byte first, the address running on across rows) and 0x1A (show or hide); register 4 reads ABI 1.8 and register 0x0c the geometry `0x02800168`. On the BL616, `tang_core_load` now caches the desktop ABI it reads at load (`tang_core_desktop_abi`), which gates the block glyphs at 1.7 and the plane at 1.8; `tang_plane.c` shows the plane and writes rows under a bounded lock; and `tinyreader_app.cpp`, the Reader, lists pictures under `/root/media/reader`, goes full screen, shows the plane and streams the file through TinyDesk's `td_image_*` in a task, box-filtering down or repeating pixels up and sending each finished row, with zoom from 1x to 8x, pan and page turns from keys, the wheel, and pad A/B as left/right clicks. `tools/tests/test_desktop_plane.sh` drives real UART frames through the link and the HDMI raster and checks 20 pixels for position, doubling, a line's first pixel, run-on, clipping past the end and on/off; it fails with the look-ahead one short (7 checks) or the doubling removed (12). Desktop core seed 3 of eight -- the only one to pass -- `tinytang.bin` sha256 `13989970c925b5f960ec68fbedc57a882eb2a558c1137cf2746722ac1e033300`, pixel clock 81.26 MHz against 74.25; firmware `86ff89c-dirty.958a440`, 47 of 47 host tests. On the board after a relay power-up `fpgar 4` read `0x00010008` and `fpgar c` `0x02800168`, and the operator opened a 1280x1726 scan of Nintendo Power issue 1 page 9 in the Reader and reported that it looks great and loads in a satisfyingly retro way."
  consequence: "Pictures and scanned pages can now be read on the desktop core with the BL616 doing all the decoding and scaling, and the plane is available to any later full-screen app. Three limits are recorded. Seven of eight placements of the 1.8 core failed the pixel clock, on the unchanged HDMI encoder's TMDS adder chain, because the plane's block RAMs displace it; a later change to this core may need a wider seed sweep, or an 8-bit plane at half the block RAM. A full screen takes about 2.3 s at 2 Mbaud plus the file read, which the operator likes as it is but which a faster UART or an 8-bit mode would cut. And the Reader reads BMP, PPM and PGM only, so JPEG 2000 scans are converted on a PC first; a JPEG decoder (TJpgDec) is the natural next format. The heap is 6 KB lower at 77,964 bytes free, from the Reader's and the plane's static row buffers."
  sources:
    - "`fpga/desktop/pixplane.sv`, `desktop_link.v` commands 0x18-0x1A, `desktop_hdmi.sv`, `desktop_top.sv`, `desktop_regs.sv` registers 4 and 0x0c; `tools/desktop_open/synth.ys`, `fpga/desktop/build.tcl`"
    - "`ports/bl616/tang_plane.c`/`.h`, `tinyreader_app.cpp`, `tdsh_tang_flash.c` and `tang_core_load.h` (`tang_core_desktop_abi`), `td_desktop_bl616.c`, `CMakeLists.txt` (`TD_MAX_APPS=28`)"
    - "`tools/tests/sim/tb_desktop_plane.sv`, `tools/tests/test_desktop_plane.sh`; `tb_desktop_uart.sv` and `test_desktop_core.sh` updated for ABI 1.8 and the geometry read"
    - "`build/desk18-s1` to `-s8` logs and `build/desk18-s3/out/provenance.txt`; `BUILDING.md`"
    - "Escapement's `tinydesk-twatch` port (`display_picture_rgb`, `display_pixels_claimed`) as the model"
  verification: "Simulated end to end and mutation-tested; built, flashed, deployed and power-cycled on 2026-11-17; accepted by the operator on the board with a scanned page. Not verified: an HDMI capture of the Reader, because the capture card showed no signal at the time, and zoom, pan and page turns beyond the operator's first look."

- record_id: TDESK-020
  kind: TOOLCHAIN
  topic_id: TDESK
  title: "A 1280x720 RGB565 framebuffer in the dock SDRAM, on the pixel clock, holds in simulation with no timing violation and 3 block RAMs instead of 228"
  status: MEASURED
  verified_date: 2026-11-17
  statement: "`fpga/desktop/fb_sdram.sv` is the successor to the 640x360 plane: the picture lives in one W9825G6KH-6 die of the dock's SDRAM (PSX-005, TinyGBA's `sdram_probe.v` for the single chip select) and only two 1280-word line buffers stay on chip. The controller runs on the 74.25 MHz pixel clock itself -- no new PLL, one domain for the controller and the scanout, CAS latency 2 -- with datasheet timings of tRCD 2, tRP 2, tRAS 4, tRC 5, tWR 2 and tMRD 2 clocks. Line y lives at word y*1536 of bank 0, three 512-word rows. At the start of each raster line it fetches the next line into the other buffer in back-to-back eight-word bursts with auto-precharge on each row's last, then owes four refreshes, then drains writes from a 64-entry Gray-pointer FIFO on the link's clock, each as ACT then WRITE with auto-precharge. The scanout uses the plane's four-pixel look-ahead at 1:1. A new pin-level model, `tools/tests/sim/sdram_w9825_model.sv`, implements bursts, single-location writes and auto-precharge and counts every command issued early by those timings; TinyGBA's model answers one word per command and forgives early commands, so it could not test this. `tools/tests/test_fb_sdram.sh` writes 1,597 pixels through the link-side port -- corners, both sides of every row boundary in a line, the last line, a whole gradient line and 300 scattered points, at about ten times UART speed -- and compares all 921,600 visible pixels of a frame: 0 mismatches, 0 timing violations, no underrun, no dropped write, the longest fetch 1,297 of 1,650 clocks, 3,000 refreshes in a frame against 2,133 needed and the longest gap 2,925 clocks against 4,632. Exactly one read alignment passes, READ_DELAY 2; 0 and 1 fail on 1,597 and 1,906 pixels. Removing the refreshes fails on their count and a tRCD of 1 on 7,511 violations. Synthesised alone with the open flow it is about 1,500 cells: 3 DPX9B block RAMs for the line buffers and 40 RAM16SDP4 for the FIFO."
  consequence: "The design that frees the block RAM is sound on paper and in a model that checks the part's timing, which is the step before risking the board's boot core on it. Two findings came out of building the bench and are worth keeping. A first FIFO of 16 entries dropped writes under the stress rate, because nothing drains while a fetch holds the part for up to 17.5 us; 64 entries and a sticky `dropped` flag fixed it. And the bench at first compared each colour with the raster position one clock late, as the plane bench rightly does through desktop_hdmi's extra register; here that hid a capture one word late behind an equal and opposite offset, visible only as the last word of each row going black. Not yet established: the module is not wired into the desktop core, and the read alignment on the board -- I/O delays and the SDRAM clock's phase -- may differ from the model's 2, so the integration should make it a register rather than a constant."
  sources:
    - "`fpga/desktop/fb_sdram.sv`; `tools/tests/sim/sdram_w9825_model.sv`, `tools/tests/sim/tb_fb_sdram.sv`, `tools/tests/test_fb_sdram.sh`"
    - "PSX-005 for the part; TinyGBA `fpga/gba/diag/sdram_probe.v` and `fpga/gba/tinygba.cst` for the module's pins and its single chip select; TinySNES `sdram_cl2_2ch.v` and TinyGBA `sdram_gba.v` as references"
    - "yosys with read_slang and `synth_gowin -family gw5a` on fb_sdram.sv alone, 2026-11-17"
    - "Record TDESK-019 for the 640x360 plane this replaces"
  verification: "Simulated and mutation-tested on 2026-11-17; host tests 48 of 48. Not built into a bitstream and not run on hardware."

- record_id: TDESK-021
  kind: TOOLCHAIN
  topic_id: TDESK
  title: "Desktop ABI 1.9: the pixel plane is 1280x720 in the dock's SDRAM, shown 1:1, and reads back every frame intact on the board at one read alignment"
  status: VERIFIED
  verified_date: 2026-11-17
  statement: "TDESK-020's `fb_sdram.sv` replaces the 640x360 block-RAM plane in the desktop core. The link's 0x18 cursor is now x and y, 0x19 runs it along a row and on to the next with y parked at 1023 off the picture, and a new frame 0x1B sets the SDRAM read alignment at run time: bits 2:0 clocks from READ to capture, bit 3 sampling on the falling edge half a clock earlier, with 3 on the rising edge at reset. Register 4 reads 0x00010009 and 0x0c reads 1280x720; 0x10 reads the plane's status (ready, sticky underrun and dropped-write bits, the alignment in force, a count of checksums taken, the longest fetch) and 0x14/0x18 a Fletcher-style checksum of the last frame scanned out, 921,600 RGB565 pixels with s2 += s1 and s1 += p in raster order, carried into the link's clock by a toggle. The SDRAM pins are TinyGBA's, its clock is an ODDR driven low after the pixel clock's rising edge and high after its falling one, and `pixplane.sv` is gone. Block RAM falls from 242 to 17 and LUT4 rises from 8,853 to 8,958. Of eight seeds only seed 4's routed pixel clock met 74.25 MHz, at 75.91 (TOOL-023); it passed the topology and SPINE17 gates and was deployed. On the board register 0x10 read 0x83cb0511: ready, no underrun, no dropped write, alignment 3, longest fetch 1,297 clocks, the same figure as simulation. `tools/plane_sweep.py` drew a 1280x720 test picture through the shell's `fpgapipe` in 9.4 seconds and tried all fourteen alignments: only 3 on the rising edge returned the frame intact, 3 frames of 3, and the half-clock neighbours on both sides failed. At that setting 7,200 consecutive frames, two minutes, all matched. An HDMI capture showed the picture full screen with its 64-pixel grid and one-pixel checkerboard, and after a power cycle the text layer and prompt were normal."
  consequence: "The plane no longer costs the block RAM and the screen has four times the pixels at the core's native resolution. The read window is narrower than a clock and centred on the built-in 3, so the margin is real but not wide; the sweep tool exists to re-measure it if a board, module or temperature disagrees, and 0x1B moves it without a rebuild. The firmware still draws 640x360 rows, which on this core land 1:1 in the top-left quarter until the Reader learns the geometry from 0x0c."
  sources:
    - "`fpga/desktop/fb_sdram.sv`, `desktop_hdmi.sv`, `desktop_link.v`, `desktop_regs.sv`, `desktop_top.sv`, `desktop.cst`"
    - "`tools/tests/sim/tb_desktop_plane.sv` and `tb_fb_sdram.sv`; `tools/plane_sweep.py`"
    - "Build `build/desk19-s4/out/`, `desktop.bin` sha256 9c63348843e25e49d8aa3557bdc0a468bed2c8e5a9b35e66692381f072d260c3"
    - "Records TDESK-019 (the 640x360 plane), TDESK-020 (the controller in simulation), TOOL-023 (the timing gate)"
  verification: "Simulated: the plane bench sends UART frames through desktop_link and desktop_hdmi into the SDRAM model, 36 checks including the frame checksum, and fails when the row carry, the 0x1B decode or the cursor parking is broken. Measured on the board on 2026-11-17 by register reads, the fourteen-setting sweep, the 7,200-frame soak and an HDMI capture. Not yet looked at by the operator."

- record_id: TDESK-022
  kind: TOOLCHAIN
  topic_id: TDESK
  title: "The Reader draws at the plane's reported size, 1280x720 on desktop ABI 1.9, and a scanned magazine page reads comfortably at 2x"
  status: VERIFIED
  verified_date: 2026-11-17
  statement: "`tang_plane_size` reads the plane's width and height from the core's register 0x0c once per loaded core, keyed by the cached ABI word, and falls back to 640x360 for ABI 1.8 or 1280x720 for 1.9 if the register does not answer. `tang_plane_write` takes a run of up to the plane's width and sends it as one cursor frame and frames of 640 pixels, since one frame carries at most 1,021. The Reader takes the size when a picture opens, fits and scales to it, maps a screen cell to 8 or 16 plane pixels to match, and sends only the columns that this picture or the last one can cover, clearing the rest of the plane once when it is shown, so a portrait page's black margins are not resent on every row. Firmware `12895d5-dirty.22ce042` with the ABI 1.9 core read geometry 0x050002d0 on the board, and the operator opened the 1280x1726 magazine page, zoomed with A, found it working but laggy, and passed it. An HDMI capture at 2x showed the page 1,068 pixels wide with its body text sharp and readable."
  consequence: "The plane's fourfold pixel count reaches the screen, and the Reader still runs on a 640x360 core. Every repaint now moves up to four times the data over the same 2 Mbaud link, about 12.8 ms per full row, which is the lag the operator saw on zoom; a faster link or redrawing only what a pan exposes is what would remove it."
  sources:
    - "`ports/bl616/tang_plane.c`, `tang_plane.h`, `tinyreader_app.cpp`"
    - "Records TDESK-019 (the Reader at 640x360) and TDESK-021 (the ABI 1.9 plane)"
  verification: "Operator test on 2026-11-17, passed, with an HDMI capture of the zoomed page; host tests 49 of 49."

- record_id: TDESK-023
  kind: TOOLCHAIN
  topic_id: TDESK
  title: "Desktop ABI 1.10 runs the BL616 link at 10 Mbaud, negotiated after every desktop load"
  status: VERIFIED
  verified_date: 2026-11-17
  statement: "`fpga/desktop/link_uart.sv` replaces the fpga4fun UART in `desktop_link`. Its bit timing runs on the 50 MHz crystal, 25, 10 or 5 clocks per bit for 2, 5 or 10 Mbaud, against the BL616's 20, 8 or 4 clocks of 40 MHz (BL6-011), and bytes cross into the 21.49 MHz link clock by toggle handshakes. Register opcode 0x03 (EXTCTL-001) accepts 2,000,000, 5,000,000 or 10,000,000 and refuses any other value with status 6; the reply goes at the old rate and the link moves once its stop bit has left. Capabilities read 0x1b, register 4 reads 0x0001000a, 0x1c reads the rate in bits per second and 0x20 fallbacks[31:16] and framing errors[15:0]. Above 2 Mbaud a line held low for 150 crystal clocks, 3 us, makes the core drop to 2 Mbaud and abandon any half-read frame; a 0x00 at 2 Mbaud is 4.5 us low, the longest low run of a 5 Mbaud character is 1.8 us. The firmware brings both ends to 2 Mbaud before every core load (`tang_fpga_link_slow`: retune, then four zeros), asks a desktop of ABI 1.10 or later for 10 Mbaud and then 5 (`tang_fpga_link_fast`), and believes a rate only after a CRC-checked read of 0x1c at it, falling back by zeros otherwise. `fpgabaud` shows the rate and counts or negotiates 2, 5 or 10 Mbaud, with `-raw` keeping the old unannounced retune. Seed 2 of eight met the pixel clock at 75.90 MHz; `sys_clk` reached 149.03 MHz against 50. On the board, firmware `92c7318-dirty.003322f` negotiated 10 Mbaud at load with no framing error; `planefill` sent 1,843,200 bytes in 1,858 ms at 10 Mbaud (992 KB/s), 3,689 ms at 5 (499 KB/s) and 9,190 ms at 2 (200 KB/s); a 60 s soak of `tools/plane_sweep.py` checked 3,600 frames of the BL616-drawn picture, none bad, with every reply CRC-checked at 10 Mbaud, and a PC-drawn picture through `fpgapipe` (741 KB/s) passed 1,800 more. Each move down counted one fallback and one framing error, and after `fpgabaud -raw 2000000` left the core at 10 Mbaud and unreachable, `fpgabaud 2000000` brought it back. `readerdraw` timed a 1280x1726 BMP page at 1x: 17,633 ms at 2 Mbaud, 12,085 at 5 and 10,197 at 10, of which the link was 9,224, 3,752 and 1,930 ms and reading and decoding the file about 7,750 ms at every rate."
  consequence: "The link is no longer what limits the Reader: the card is, at about 860 KB/s for a 6.6 MB BMP, so a faster page needs larger reads or a smaller file format, not a faster wire. Game cores are untouched: every load starts at 2 Mbaud, and the zeros that precede it are ignored between frames by every core's parser. A BL616 that resets while the desktop core is fast can always recover it with `fpgabaud 2000000`. 13.3 Mbaud is a whole divider at the BL616 but 3.75 crystal clocks per bit at the core, so it was not offered."
  sources:
    - "`fpga/desktop/link_uart.sv`, `desktop_link.v`, `desktop_regs.sv`; `ports/bl616/tang_fpga_uart.c`, `tdsh_tang_flash.c`, `tinyreader_app.cpp`; `tools/plane_sweep.py`"
    - "Benches `tools/tests/test_link_uart.sh` (69 checks: every rate, 3% skew, exact transmit bit times, framing errors, glitches, the fallback threshold; nine mutations caught), `test_desktop_core.sh` (negotiation, refusal and fallback through the link), `test_desktop_plane.sh` (the plane at 10 Mbaud, sixteen rows back to back, no dropped write), `test_tang_fpga_uart.sh` and `test_tang_flash.sh` (the firmware's negotiation and load order)"
    - "Records EXTCTL-001 (opcode 0x03), BL6-007 (filling the TX FIFO), BL6-011 (the BL616's dividers), TDESK-022 (the Reader's lag)"
  verification: "On the board on 2026-11-17 with the measurements above, an HDMI capture of the BL616-drawn picture, and the operator's pass of the Reader at 10 Mbaud; host tests 50 of 50. Revised 2026-11-17 (core-log entry 49): the 7.7 s and 860 KB/s put down to the card were the Reader's row-by-row reads through td_image and the stdio layer; the same card reads a 1,843,200-byte spread in 126 ms, 14.6 MB/s, in 16 KB f_read calls (TDESK-024), so a picture page's time is in that read path, not the card."

- record_id: TDESK-024
  kind: TOOLCHAIN
  topic_id: TDESK
  title: "TinyReader turns book pages in one frame from twelve SDRAM buffers (desktop ABI 1.11)"
  status: VERIFIED
  verified_date: 2026-11-17
  statement: "The desktop core's plane keeps twelve 1280x720 pictures in the SDRAM: buffer b is bank b / 3 from row (b % 3) * 2160, three per bank. Each write carries its buffer through the controller's FIFO; frame 0x1C picks the write buffer and 0x1D the shown one, taken when the frame's line 0 is fetched so a switch never tears, values above 11 ignored. Register 4 reads 0x0001000b, 0x24 reads 0x0c000000 with the write buffer in bits 11:8 and the requested one in 3:0, and 0x10[15:12] the buffer on screen. The Reader app is now TinyReader and opens `.trb` books made on the PC by `tools/make_book.py` from a PDF, CBZ, CBR or image folder: 1280x720 spreads in big-endian RGB565, sector-aligned (docs/tinyreader-books.md). Buffer 0 stays the pictures'; a task loads the spreads around the one being read into the other eleven in the order current, next, previous, then two ahead for every one back (`ports/bl616/tang_book.c`), reusing the least recently shown buffer outside that window, and a turn to a held spread is one 0x1D. Pages wider than tall, eleven fold-outs in the Zelda guide, are shown alone. On the board, firmware `31fd782-dirty.48f603d` with core `a0f328f73820` loaded a spread in 1,993 to 1,996 ms, 125 to 126 ms of it reading the card in 16 KB reads and 1,866 to 1,869 ms on the 10 Mbaud link; all eleven book buffers matched their spreads' checksums computed from the file on the PC, each shown two frames after its 0x1D (once three), with no dropped write. The operator read the 161-page, 88-spread, 162 MB guide and passed it."
  consequence: "A book reads like a book: once the window has filled, about 2 s per spread in the background, page turns are immediate, and only flipping faster than one spread every 2 s outruns the loader, which then draws the spread in. The link, not the card, sets that 2 s. A core before ABI 1.11 still opens books, one buffer, drawing each spread in."
  sources:
    - "`fpga/desktop/fb_sdram.sv`, `desktop_link.v`, `desktop_regs.sv`, `desktop_hdmi.sv`; `ports/bl616/tang_book.c`, `tang_plane.c`, `tinyreader_app.cpp`; `tools/make_book.py`, `tools/plane_sweep.py --book`; docs/tinyreader-books.md"
    - "Benches `tools/tests/test_desktop_plane.sh` (hidden writes, a switch asked mid-frame landing whole on the next frame, buffers 4 and 11 in banks 1 and 3, refusal of 12; two mutations caught) and `test_make_book.sh` (layouts, fold-outs, labels, the firmware's parser and cache planning)"
    - "Records TDESK-021 (the SDRAM plane), TDESK-023 (the 10 Mbaud link), TOOL-024 (the timing fix that let this core build)"
  verification: "On the board on 2026-11-17 (core-log entry 49): the buffer check by `tools/plane_sweep.py --book`, HDMI captures of a spread and of a fold-out, and the operator's pass; host tests 52 of 52."
