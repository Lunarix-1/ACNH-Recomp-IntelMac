// Which links of GitHub's answer about a release the launcher takes (desktop.cpp): this Intel Mac port's own
// repository only.
#pragma once

#include <string_view>

// Whether url is https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/<path>...: the exact prefix, with nothing in the rest that
// leads out of it ("..", or a % that may hide one).
inline bool is_project_url(std::string_view url, std::string_view path = "") {
    if (url.find("..") != std::string_view::npos || url.find('%') != std::string_view::npos) return false;
    const std::string_view repo = "https://github.com/Lunarix-1/ACNH-Recomp-IntelMac/";
    if (url.substr(0, repo.size()) == repo && url.substr(repo.size(), path.size()) == path) return true;
    return false;
}
