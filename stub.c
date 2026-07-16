// Main executable of a tui2app-generated app (ghostty mode).
// A tiny Mach-O stub that execs the bundled ghostty with the app's config.
// (A shell script cannot be the main executable of a signed bundle —
// launchd refuses to spawn it — hence this stub.)
//
// Before launching it compares a recorded size+mtime stamp of the source
// /Applications/Ghostty.app binary; if Ghostty was updated, it re-runs the
// recorded rebuild script so the copy follows automatically.
#include <limits.h>
#include <mach-o/dyld.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

#define SRC_GHOSTTY "/Applications/Ghostty.app/Contents/MacOS/ghostty"

static void maybe_rebuild(const char *resources) {
    char stamp_path[PATH_MAX];
    snprintf(stamp_path, sizeof(stamp_path), "%s/ghostty-src.stamp", resources);
    FILE *f = fopen(stamp_path, "r");
    if (f == NULL) return;
    long long size = -1, mtime = -1;
    char script[PATH_MAX] = "";
    fscanf(f, "%lld %lld\n", &size, &mtime);
    if (fgets(script, sizeof(script), f) != NULL)
        script[strcspn(script, "\n")] = '\0';
    fclose(f);

    struct stat st;
    if (stat(SRC_GHOSTTY, &st) != 0) return;  // source gone: launch as-is
    if ((long long)st.st_size == size && (long long)st.st_mtime == mtime) return;

    // Ghostty was updated — rebuild the copy (on failure, launch the old one)
    if (script[0] == '\0' || access(script, X_OK) != 0) return;
    char cmd[PATH_MAX + 32];
    snprintf(cmd, sizeof(cmd), "\"%s\" >/dev/null 2>&1", script);
    system(cmd);
}

int main(void) {
    char path[PATH_MAX];
    uint32_t sz = sizeof(path);
    if (_NSGetExecutablePath(path, &sz) != 0) return 1;

    char resolved[PATH_MAX];
    if (realpath(path, resolved) == NULL) return 1;

    char *slash = strrchr(resolved, '/');
    if (slash == NULL) return 1;
    *slash = '\0';  // resolved = .../<Name>.app/Contents/MacOS

    char resources[PATH_MAX];
    snprintf(resources, sizeof(resources), "%s/../Resources", resolved);
    maybe_rebuild(resources);

    char ghostty[PATH_MAX];
    char confarg[PATH_MAX + 32];
    snprintf(ghostty, sizeof(ghostty), "%s/ghostty", resolved);
    snprintf(confarg, sizeof(confarg), "--config-file=%s/app.conf", resources);

    char *args[] = {
        ghostty,
        "--config-default-files=false",
        confarg,
        NULL,
    };
    execv(ghostty, args);
    perror("execv ghostty");
    return 1;
}
