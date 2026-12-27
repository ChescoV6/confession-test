#!/usr/bin/env python3
"""Verify an unsigned Gratia IPA and update an AltStore/BariStore source JSON."""

from __future__ import annotations

import argparse
from datetime import datetime, timezone
import hashlib
import json
from pathlib import Path
import plistlib
import re
import sys
from urllib.parse import quote
import zipfile


ICON_PATH = "Gratia/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png"


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def read_ipa_metadata(ipa_path: Path) -> dict[str, str]:
    with zipfile.ZipFile(ipa_path) as archive:
        if archive.testzip() is not None:
            raise ValueError(f"Corrupt ZIP entry inside {ipa_path.name}")
        plist_candidates = [
            name
            for name in archive.namelist()
            if re.fullmatch(r"Payload/[^/]+\.app/Info\.plist", name)
        ]
        if len(plist_candidates) != 1:
            raise ValueError(
                f"Expected exactly 1 app Info.plist in {ipa_path.name}, "
                f"found {plist_candidates}"
            )
        info = plistlib.loads(archive.read(plist_candidates[0]))

    bundle_id = str(info.get("CFBundleIdentifier", "")).strip()
    version = str(info.get("CFBundleShortVersionString", "")).strip()
    build_version = str(info.get("CFBundleVersion", "")).strip()
    display_name = str(
        info.get("CFBundleDisplayName") or info.get("CFBundleName") or "Gratia"
    ).strip()
    min_os = str(info.get("MinimumOSVersion", "")).strip()

    if not bundle_id or not version or not build_version:
        raise ValueError(
            "IPA Info.plist is missing CFBundleIdentifier, "
            "CFBundleShortVersionString, or CFBundleVersion"
        )

    return {
        "bundle_id": bundle_id,
        "name": display_name,
        "version": version,
        "build_version": build_version,
        "min_os": min_os,
    }


def version_sort_key(entry: dict) -> tuple:
    raw_version = str(entry.get("version", "0")).strip()
    if raw_version[:1] in {"v", "V"} and raw_version[1:2].isdigit():
        raw_version = raw_version[1:]
    parts = [part for part in re.split(r"[.\-_]", raw_version) if part]
    numeric_core: list[tuple[int, int, str]] = []
    for part in parts:
        if part.isdigit():
            numeric_core.append((0, int(part), ""))
        else:
            numeric_core.append((1, 0, part.lower()))

    raw_build = str(entry.get("buildVersion") or entry.get("buildNumber") or "0")
    build_key = (0, int(raw_build), "") if raw_build.isdigit() else (1, 0, raw_build)
    return (numeric_core, build_key, str(entry.get("date", "")))


def asset_name_from_url(url: str) -> str:
    return url.rsplit("/", 1)[-1].split("?", 1)[0]


def source_links(repo: str, sha: str, asset: str) -> str:
    if not re.fullmatch(r"[0-9a-f]{40}", sha):
        raise ValueError("A full source commit is required")
    root = f"https://github.com/{repo}"
    return (
        f"- `{asset}` · [Source at `{sha}`]({root}/tree/{sha}) "
        f"· [Download ZIP]({root}/archive/{sha}.zip)"
    )


def format_description(
    run_number: str,
    sha: str,
    commit_message: str,
    run_url: str,
    source_url: str,
) -> str:
    short_sha = sha[:7] if sha else "unknown"
    lines = [f"Build #{run_number} ({short_sha})"]
    cleaned = commit_message.strip()
    if cleaned:
        lines.extend(["", cleaned])
    if run_url:
        lines.extend(["", f"CI run: {run_url}"])
    lines.extend(["", f"Source code: {source_url}"])
    return "\n".join(lines)


def safe_asset_name(name: str, version: str, build_version: str) -> str:
    label = re.sub(r"[^A-Za-z0-9._-]+", "-", name).strip("-") or "Gratia"
    version_label = re.sub(r"[^A-Za-z0-9._-]+", "-", version).strip("-")
    build_label = re.sub(r"[^A-Za-z0-9._-]+", "-", build_version).strip("-")
    return f"{label}-{version_label}-{build_label}-unsigned.ipa"


def build_source(
    *,
    repo: str,
    tag: str,
    ipa_path: Path,
    existing_source: dict | None,
    run_number: str,
    sha: str,
    commit_message: str,
    run_url: str,
    keep: int,
    date_iso: str,
) -> tuple[dict, bool, list[str], Path, str, str]:
    if not re.fullmatch(r"[0-9a-f]{40}", sha):
        raise ValueError("A full 40-character source commit is required")

    metadata = read_ipa_metadata(ipa_path)
    asset_name = safe_asset_name(
        metadata["name"], metadata["version"], metadata["build_version"]
    )

    if ipa_path.name != asset_name:
        renamed = ipa_path.with_name(asset_name)
        if renamed.exists():
            renamed.unlink()
        ipa_path.rename(renamed)
        ipa_path = renamed

    sha256_hex = sha256_file(ipa_path)
    owner = repo.split("/", 1)[0]
    source_url = f"https://github.com/{repo}/tree/{sha}"
    icon_url = f"https://raw.githubusercontent.com/{repo}/main/{ICON_PATH}"
    download_url = (
        f"https://github.com/{repo}/releases/download/"
        f"{quote(tag)}/{quote(ipa_path.name)}"
    )

    new_version = {
        "version": metadata["version"],
        "buildVersion": metadata["build_version"],
        "buildNumber": metadata["build_version"],
        "date": date_iso,
        "localizedDescription": format_description(
            run_number=run_number,
            sha=sha,
            commit_message=commit_message,
            run_url=run_url,
            source_url=source_url,
        ),
        "downloadURL": download_url,
        "sourceRevision": sha,
        "sourceURL": source_url,
        "size": ipa_path.stat().st_size,
        "sha256": sha256_hex,
    }
    if metadata["min_os"]:
        new_version["minOSVersion"] = metadata["min_os"]

    previous_versions: list[dict] = []
    if existing_source:
        for app in existing_source.get("apps", []):
            if app.get("bundleIdentifier") == metadata["bundle_id"]:
                previous_versions = [
                    version
                    for version in app.get("versions", [])
                    if isinstance(version, dict) and version.get("downloadURL")
                ]
                break

    version_id = (new_version["version"], new_version["buildVersion"])
    merged = [
        version
        for version in previous_versions
        if (
            str(version.get("version", "")),
            str(version.get("buildVersion") or version.get("buildNumber") or ""),
        )
        != version_id
    ]
    merged.append(new_version)
    merged.sort(key=version_sort_key, reverse=True)
    kept_versions = merged[:keep]

    for version in kept_versions:
        revision = str(version.get("sourceRevision", ""))
        if not re.fullmatch(r"[0-9a-f]{40}", revision):
            raise ValueError("Retained source entry is missing a full sourceRevision")
        version_url = f"https://github.com/{repo}/tree/{revision}"
        version["sourceURL"] = version_url
        description = str(version.get("localizedDescription", ""))
        if version_url not in description:
            version["localizedDescription"] = f"{description}\n\nSource code: {version_url}"

    should_upload_ipa = any(
        (
            str(version.get("version", "")),
            str(version.get("buildVersion") or version.get("buildNumber") or ""),
        )
        == version_id
        for version in kept_versions
    )
    kept_assets = [
        asset_name_from_url(str(version.get("downloadURL", "")))
        for version in kept_versions
        if version.get("downloadURL")
    ]

    latest = kept_versions[0]
    source = {
        "name": metadata["name"],
        "identifier": f"{metadata['bundle_id'].lower()}.source",
        "subtitle": "A guide for your confession (automatic builds)",
        "description": (
            "Rolling unsigned iOS builds of Gratia from main, published only "
            "after the unit tests and Release IPA build pass."
        ),
        "iconURL": icon_url,
        "website": f"https://github.com/{repo}",
        "apps": [
            {
                "name": metadata["name"],
                "bundleIdentifier": metadata["bundle_id"],
                "developerName": owner,
                "subtitle": "A guide for your confession (automatic build)",
                "localizedDescription": (
                    "Unsigned iOS 26+ builds of Gratia from main, published "
                    "only after the unit tests and Release IPA build pass."
                ),
                "iconURL": icon_url,
                "category": "lifestyle",
                "beta": True,
                "version": latest["version"],
                "versionDate": latest["date"],
                "versionDescription": latest["localizedDescription"],
                "downloadURL": latest["downloadURL"],
                "size": latest["size"],
                "versions": kept_versions,
            }
        ],
    }
    return source, should_upload_ipa, kept_assets, ipa_path, sha256_hex, source_url


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", required=True, help="owner/repo")
    parser.add_argument("--tag", default="latest", help="Release tag name")
    parser.add_argument("--ipa", required=True, type=Path, help="Path to unsigned .ipa")
    parser.add_argument(
        "--existing",
        type=Path,
        help="Existing apps.json downloaded from the release (optional)",
    )
    parser.add_argument("--output", required=True, type=Path, help="Output apps.json")
    parser.add_argument("--run-number", required=True)
    parser.add_argument("--sha", required=True)
    parser.add_argument("--commit-message", default="")
    parser.add_argument("--run-url", default="")
    parser.add_argument("--keep", type=int, default=3)
    parser.add_argument(
        "--date",
        default="",
        help="Override ISO-8601 UTC timestamp (YYYY-MM-DDTHH:MM:SSZ)",
    )
    parser.add_argument("--asset-path-out", type=Path)
    parser.add_argument("--sha256-file-out", type=Path)
    parser.add_argument("--keep-assets-out", type=Path)
    parser.add_argument("--should-upload-out", type=Path)
    parser.add_argument("--source-links-out", type=Path)
    return parser.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    if args.keep < 1:
        raise ValueError("--keep must be at least 1")

    existing_source: dict | None = None
    if args.existing and args.existing.exists():
        loaded = json.loads(args.existing.read_text(encoding="utf-8"))
        if isinstance(loaded, dict):
            existing_source = loaded

    date_iso = args.date or datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    source, should_upload_ipa, kept_assets, ipa_path, sha256_hex, _ = build_source(
        repo=args.repo,
        tag=args.tag,
        ipa_path=args.ipa.resolve(),
        existing_source=existing_source,
        run_number=args.run_number,
        sha=args.sha,
        commit_message=args.commit_message,
        run_url=args.run_url,
        keep=args.keep,
        date_iso=date_iso,
    )

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(
        json.dumps(source, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    if args.asset_path_out:
        args.asset_path_out.write_text(str(ipa_path) + "\n", encoding="utf-8")
    if args.sha256_file_out:
        args.sha256_file_out.write_text(
            f"{sha256_hex}  {ipa_path.name}\n", encoding="utf-8"
        )
    if args.keep_assets_out:
        args.keep_assets_out.write_text(
            "\n".join(kept_assets) + ("\n" if kept_assets else ""),
            encoding="utf-8",
        )
    if args.should_upload_out:
        args.should_upload_out.write_text(
            "true\n" if should_upload_ipa else "false\n", encoding="utf-8"
        )
    if args.source_links_out:
        versions = source["apps"][0]["versions"]
        rows = [
            source_links(
                args.repo,
                version["sourceRevision"],
                asset_name_from_url(version["downloadURL"]),
            )
            for version in versions
        ]
        args.source_links_out.write_text("\n".join(rows) + "\n", encoding="utf-8")

    print(
        f"Verified {ipa_path.name} ({sha256_hex[:12]}...) -> {args.output} "
        f"(upload={should_upload_ipa}, keep={len(kept_assets)})"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
