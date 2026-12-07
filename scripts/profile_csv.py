import argparse

import pandas as pd


def load_csv(path):
    """Read a CSV with every value kept as text, exactly as written."""
    return pd.read_csv(path, dtype=str, keep_default_na=False)


def profile(df, key=None):
    print(f"Rows: {len(df)}")
    print()
    print(f"{'column':35} {'blanks':>8} {'distinct':>10}")
    for col in df.columns:
        blanks = (df[col] == "").sum()
        distinct = df[col].nunique()
        print(f"{col:35} {blanks:>8} {distinct:>10}")
    if key:
        extra_rows = df.duplicated(subset=key).sum()
        print()
        print(f"Duplicate rows for key {key}: {extra_rows}")


def main():
    parser = argparse.ArgumentParser(description="Profile a CSV file.")
    parser.add_argument("path", help="Path to the CSV file")
    parser.add_argument("--key", nargs="+", help="Column(s) that should be unique")
    args = parser.parse_args()

    df = load_csv(args.path)
    print(f"File: {args.path}")
    profile(df, args.key)


if __name__ == "__main__":
    main()
