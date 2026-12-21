#!/usr/bin/env python3
"""Fail if the Share Extension cannot appear for a Safari webpage share.

Safari commonly hands the share sheet two public.url values for one page
(redirects such as hersheyland.com -> www.hersheyland.com, or a canonical
URL plus an alternate). NSExtensionActivationSupportsWebURLWithMaxCount is
a maximum: a value of 1 hides the extension when Safari shares two URLs.
TRUEPREDICATE would show the extension, but App Store validation rejects it.
"""

from __future__ import annotations

import plistlib
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
PLIST_PATH = REPO_ROOT / "ShareExtension" / "Info.plist"

# Safari has been observed to share two URLs for one page. Keep headroom.
MIN_WEB_URL_COUNT = 2


def activation_rule(plist: dict) -> object:
    extension = plist.get("NSExtension")
    if not isinstance(extension, dict):
        raise SystemExit("ShareExtension/Info.plist is missing NSExtension")
    attributes = extension.get("NSExtensionAttributes")
    if not isinstance(attributes, dict):
        raise SystemExit("ShareExtension/Info.plist is missing NSExtensionAttributes")
    if "NSExtensionActivationRule" not in attributes:
        raise SystemExit("ShareExtension/Info.plist is missing NSExtensionActivationRule")
    return attributes["NSExtensionActivationRule"]


def main() -> int:
    with PLIST_PATH.open("rb") as handle:
        plist = plistlib.load(handle)

    rule = activation_rule(plist)
    errors: list[str] = []

    if rule == "TRUEPREDICATE":
        errors.append("NSExtensionActivationRule must not be TRUEPREDICATE")
    elif isinstance(rule, str):
        compact = " ".join(rule.split())
        if "public.url" not in compact:
            errors.append("predicate activation rule must match public.url")
        if ".@count >= 1" not in compact and ".@count > 0" not in compact:
            errors.append(
                "predicate activation rule must allow one or more URL items "
                "(use @count >= 1, not == 1)"
            )
    elif isinstance(rule, dict):
        max_urls = rule.get("NSExtensionActivationSupportsWebURLWithMaxCount")
        if not isinstance(max_urls, int) or max_urls < MIN_WEB_URL_COUNT:
            errors.append(
                "NSExtensionActivationSupportsWebURLWithMaxCount must be "
                f">= {MIN_WEB_URL_COUNT} so Safari shares with two URLs still match; "
                f"found {max_urls!r}"
            )
        movie_count = rule.get("NSExtensionActivationSupportsMovieWithMaxCount")
        if movie_count:
            errors.append(
                "movie activation is declared, but ShareViewController does not "
                "import movies yet"
            )
    else:
        errors.append(f"unsupported NSExtensionActivationRule type: {type(rule).__name__}")

    point = plist.get("NSExtension", {}).get("NSExtensionPointIdentifier")
    if point != "com.apple.share-services":
        errors.append(f"NSExtensionPointIdentifier must be com.apple.share-services, found {point!r}")

    if errors:
        print("Share Extension activation check failed:")
        for error in errors:
            print(f"  - {error}")
        return 1

    print("Share Extension activation check OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
