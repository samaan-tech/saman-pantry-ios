#!/usr/bin/env python3
"""Fail if the Share Extension cannot appear for a Safari webpage share.

Safari commonly hands the share sheet two public.url values for one page
(redirects such as hersheyland.com -> www.hersheyland.com, or a canonical
URL plus an alternate), and may also attach text. Dictionary activation
rules hide the extension when those extra items exceed a MaxCount of 1.
A predicate that matches any public.url keeps Samaan visible.
TRUEPREDICATE would show the extension, but App Store validation rejects it.
"""

from __future__ import annotations

import plistlib
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]
PLIST_PATH = REPO_ROOT / "ShareExtension" / "Info.plist"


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
        if ".@count == 1" in compact:
            errors.append(
                "predicate activation rule must not require exactly one URL; "
                "Safari often shares two"
            )
    elif isinstance(rule, dict):
        errors.append(
            "use a predicate NSExtensionActivationRule that matches public.url; "
            "dictionary MaxCount rules hid Samaan on Safari shares"
        )
        movie_count = rule.get("NSExtensionActivationSupportsMovieWithMaxCount")
        if movie_count:
            errors.append(
                "movie activation is declared, but ShareViewController does not "
                "import movies yet"
            )
        webpage_count = rule.get("NSExtensionActivationSupportsWebPageWithMaxCount")
        if webpage_count and not plist.get("NSExtension", {}).get(
            "NSExtensionAttributes", {}
        ).get("NSExtensionJavaScriptPreprocessingFile"):
            errors.append(
                "webpage activation requires NSExtensionJavaScriptPreprocessingFile"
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
