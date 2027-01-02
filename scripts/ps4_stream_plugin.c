// Lets OrbisCast stream New Blitz with its sound, and open its menu over the game.
// GoldHEN loads plugins when a game loads its own libc.prx. New Blitz has its C library built in, so GoldHEN never gets to
// it, and the plugin is loaded here instead: once, just before the game opens its sound. Without OrbisCast nothing happens.
// The linker sends sceAudioOutInit here (--wrap, see prebuilt.py).
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

#define PLUGIN "/data/GoldHEN/plugins/orbiscast_audio_tap.prx"
#define LOG "/data/blitzrecomp/stream_plugin.log"
// Exists only while the plugin is being loaded. If the game crashed there, it is still there next time and the plugin is left
// out. Delete it to try again.
#define TRYING "/data/blitzrecomp/stream_plugin.trying"
#define TURNED_OFF "/data/blitzrecomp/stream_plugin.off"

int __real_sceAudioOutInit(void);
int32_t sceKernelOpen(const char *path, int flags, int mode);
int64_t sceKernelWrite(int fd, const void *data, size_t size);
int sceKernelClose(int fd);
int sceKernelUnlink(const char *path);
int32_t sceKernelLoadStartModule(const char *path, size_t argc, const void *argv, uint32_t flags, void *option, int *result);
int sceKernelDlsym(int32_t module, const char *name, void **address);

static int exists(const char *path) {
    int fd = sceKernelOpen(path, 0, 0);
    if (fd < 0) return 0;
    sceKernelClose(fd);
    return 1;
}

static void write_file(const char *path, const char *text) {
    int fd = sceKernelOpen(path, 0x0001 | 0x0200 | 0x0400, 0666);  // write, create, empty it first
    if (fd < 0) return;
    sceKernelWrite(fd, text, strlen(text));
    sceKernelClose(fd);
}

static void load_plugin(void) {
    char said[128];
    int (*load)(int, const char **) = NULL;
    if (!exists(PLUGIN) || exists(TURNED_OFF)) return;
    if (exists(TRYING)) { write_file(LOG, "left out: the game stopped while loading it last time\n"); return; }
    write_file(TRYING, "1");
    if (!exists(TRYING)) return;
    int32_t module = sceKernelLoadStartModule(PLUGIN, 0, NULL, 0, NULL, NULL);
    int found = module >= 0 ? sceKernelDlsym(module, "plugin_load", (void **)&load) : -1;
    int result = found == 0 && load ? load(0, NULL) : -1;
    sceKernelUnlink(TRYING);
    snprintf(said, sizeof said, "module=%08x plugin_load=%08x result=%d\n", (unsigned)module, (unsigned)found, result);
    write_file(LOG, said);
}

int __wrap_sceAudioOutInit(void) {
    static int done;
    if (!done) { done = 1; load_plugin(); }
    return __real_sceAudioOutInit();
}
