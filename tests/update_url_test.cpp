// The release links the launcher accepts (launcher/update_url.h).
#include <cstdio>

#include "update_url.h"

static int g_failed = 0;

static void expect(bool want, const char* url, const char* path = "") {
    if (is_project_url(url, path) == want) return;
    std::fprintf(stderr, "FAIL: %s (%s) should be %s\n", url, path, want ? "accepted" : "refused");
    g_failed++;
}

int main() {
    const char* dl = "releases/download/";
    // this repository: the release's page and its files
    expect(true, "https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/releases/tag/v0.13.0");
    expect(true, "https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/releases/download/v0.13.0/ACNHRecomp-v0.13.0-macOS-x64.zip", dl);
    // the original project's releases have no Intel Mac package
    expect(false, "https://github.com/Nycolazs/ProjectDodo/releases/tag/v0.13.0");
    // a page is not a release's file
    expect(false, "https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/releases/tag/v0.13.0", dl);
    expect(false, "https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/releases/download", dl);
    for (const char* path : {"", dl}) {
        expect(false, "", path);
        // other owners and repositories, look-alikes, another case
        expect(false, "https://github.com/evil/ACNH-Recomp-IntelMac/releases/download/v1/a.zip", path);
        expect(false, "https://github.com/Lunarix-12/ACNH-Recomp-IntelMac/releases/download/v1/a.zip", path);
        expect(false, "https://github.com/Lunarix-1/Other/releases/download/v1/a.zip", path);
        expect(false, "https://github.com/Lunarix-1/ACNH-Recomp-IntelMac2/releases/download/v1/a.zip", path);
        expect(false, "https://github.com/Lunarix-1/ACNH-Recomp-IntelMac.evil/releases/download/v1/a.zip", path);
        expect(false, "https://github.com/Lunarix-1/ACNH-Recomp-IntelMac-evil/releases/download/v1/a.zip", path);
        expect(false, "https://github.com/lunarix-1/acnh-recomp-intelmac/releases/download/v1/a.zip", path);
        expect(false, "https://github.com/Lunarix-1/ACNH-Recomp-IntelMac", path);
        // other schemes and hosts, a user name that looks like the host, the prefix further on
        expect(false, "http://github.com/Lunarix-1/ACNH-Recomp-IntelMac/releases/download/v1/a.zip", path);
        expect(false, "https://github.com@evil/", path);
        expect(false, "https://github.com@evil/Lunarix-1/ACNH-Recomp-IntelMac/releases/download/v1/a.zip", path);
        expect(false, "https://github.com.evil/Lunarix-1/ACNH-Recomp-IntelMac/releases/download/v1/a.zip", path);
        expect(false, " https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/releases/download/v1/a.zip", path);
        expect(false, "https://evil/?https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/releases/download/v1/a.zip", path);
        // out of the repository again
        expect(false, "https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/releases/download/../../../../evil/a.zip", path);
        expect(false, "https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/releases/download/%2e%2e/a.zip", path);
    }
    if (!g_failed) std::puts("update_url: ok");
    return g_failed ? 1 : 0;
}
