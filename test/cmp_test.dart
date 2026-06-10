// ignore_for_file: prefer_single_quotes, use_raw_strings, avoid_escaping_inner_quotes

import "package:lexical_sort/lexical_sort.dart";
import "package:lexical_sort/src/iterate.dart";
import "package:test/test.dart";

void Function(String, String) _ordered(
  String desc,
  int Function(String, String) algo,
) {
  return (String lhs, String rhs) {
    expect(
      algo(lhs, rhs) < 0,
      isTrue,
      reason: "$desc comparison \"$lhs\" < \"$rhs\" failed",
    );
    expect(
      algo(rhs, lhs) > 0,
      isTrue,
      reason: "$desc comparison \"$rhs\" > \"$lhs\" failed",
    );
  };
}

void main() {
  test("cmp", () {
    final ordered = _ordered("Cmp", cmp);
    ordered("aaa", "aaaa");
    ordered("aaa", "aab");
    ordered("AAb", "aaa");
    ordered("aab", "äáa");
    ordered("aaa", "äáb");
    ordered("T-20", "T-5");
    ordered("T-5", "Ŧ-5");
  });

  test("only alnum", () {
    final ordered = _ordered("Only-alnum", onlyAlnumCmp);
    ordered("aaa", "aaaa");
    ordered("aaa", "aab");
    ordered("AAb", "aaa");
    ordered("aab", "äáa");
    ordered("aaa", "äáb");
    ordered("_ad", "_æ");
    ordered("_ae", "_æ");
    ordered("_ae_", "_æ");
    ordered("_af", "_æ");
    ordered("T-20", "T-5");
    ordered("T-5", "Ŧ-5");
  });

  test("lexical", () {
    final ordered = _ordered("Lexical", lexicalCmp);
    ordered("aaa", "aaaa");
    ordered("aaa", "aab");
    ordered("aaa", "AAb");
    ordered("äáa", "aab");
    ordered("aaa", "äáb");
    ordered("_ad", "_æ");
    ordered("_ae", "_æ");
    ordered("_æ", "_ae_");
    ordered("_æ", "_af");
    ordered("T-20", "T-5");
    ordered("T-5", "Ŧ-5");
  });

  test("lexical only alnum", () {
    final ordered = _ordered("Lexical, only-alnum", lexicalOnlyAlnumCmp);
    ordered("aaa", "aaaa");
    ordered("aaa", "aab");
    ordered("aaa", "AAb");
    ordered("äáa", "aab");
    ordered("aaa", "äáb");
    ordered("_ad", "_æ");
    ordered("_ae", "_æ");
    ordered("_ae_", "_æ");
    ordered("_æ", "_af");
    ordered("T20", "T-21");
    ordered("T-21", "T22");
    ordered("T-21", "T3");
  });

  test("natural", () {
    final ordered = _ordered("Natural", naturalCmp);
    ordered("1", "10");
    ordered("10", "15");
    ordered("150", "220");
    ordered("334", "335");
    ordered("433", "533");
    ordered("T-1", "T-5");
    ordered("T-27", "T5");
    ordered("T-27a", "T27b");
    ordered("T-27", "Ŧ-5");
    ordered("T-5", "Ŧ-27");
    ordered("T-5", "Ŧ-5");
  });

  test("natural only alnum", () {
    final ordered = _ordered("Natural, only-alnum", naturalOnlyAlnumCmp);
    ordered("aaa", "aaaa");
    ordered("aaa", "aab");
    ordered("AAb", "aaa");
    ordered("aab", "äáa");
    ordered("aaa", "äáb");
    ordered("_ad", "_æ");
    ordered("_ae", "_æ");
    ordered("_ae_", "_æ");
    ordered("_af", "_æ");
    ordered("T20", "T-21");
    ordered("T-21", "T22");
    ordered("T3", "T-21");
  });

  test("natural lexical", () {
    final ordered = _ordered("Natural, lexical", naturalLexicalCmp);
    ordered("1", "10");
    ordered("10", "15");
    ordered("150", "220");
    ordered("334", "335");
    ordered("433", "533");
    ordered("T-1", "T-5");
    ordered("T-5", "T-27");
    ordered("T-27a", "T-27b");
    ordered("Ŧ-5", "T-27");
    ordered("T-5", "Ŧ-27");
    ordered("T-5", "Ŧ-5");
  });

  test("natural lexical only alnum", () {
    final ordered = _ordered(
      "Natural, lexical, only-alnum",
      naturalLexicalOnlyAlnumCmp,
    );
    ordered("1", "10");
    ordered("10", "15");
    ordered("150", "220");
    ordered("334", "335");
    ordered("433", "533");
    ordered("T-1", "T-5");
    ordered("T5", "T-27");
    ordered("T-27a", "T27b");
    ordered("Ŧ-5", "T-27");
    ordered("T-5", "Ŧ-27");
    ordered("T-5", "Ŧ-5");
  });

  test("sort", () {
    final strings = [
      "-",
      "-\$",
      "-a",
      "100",
      "50",
      "a",
      "ä",
      "aa",
      "áa",
      "AB",
      "Ab",
      "ab",
      "AE",
      "ae",
      "æ",
      "af",
    ];
    final stringsNat = [
      "-",
      "-\$",
      "-a",
      "50",
      "100",
      "a",
      "ä",
      "aa",
      "áa",
      "AB",
      "Ab",
      "ab",
      "AE",
      "ae",
      "æ",
      "af",
    ];

    final sortedLex = List<String>.from(strings)..sort(lexicalCmp);
    expect(sortedLex, equals(strings));

    final sortedNat = List<String>.from(stringsNat)..sort(naturalLexicalCmp);
    expect(sortedNat, equals(stringsNat));
  });

  test("iterate lexical", () {
    String it(String s) => String.fromCharCodes(iterateLexical(s));

    expect(it("Hello, world!"), "hello, world!");
    expect(it("Ω A æ b ö ß é"), "o a ae b o ss e");
    expect(it("3½/⅝ £ → € ®™"), "31/2/5/8 £ → € ®™");
    expect(it("»@« 15% ¡¹!"), "»@« 15% ¡1!");
    expect(it("🎉🦄☣"), "🎉🦄☣");
    expect(it("北亰"), "beijing");
    expect(it("ΣΣΣ"), "sss");
    expect(it("à"), "a");
  });

  test("iterate lexical only alnum", () {
    String it(String s) => String.fromCharCodes(iterateLexicalOnlyAlnum(s));

    expect(it("Hello, world!"), "helloworld");
    expect(it("Ω A æ b ö ß é"), "oaaebosse");
    expect(it("3½/⅝ £ → € ®™"), "31/25/8");
    expect(it("»@« 15% ¡¹!"), "151");
    expect(it("🎉🦄☣"), "");
    expect(it("北亰"), "beijing");
    expect(it("ΣΣΣ"), "sss");
    expect(it("à"), "a");
  });

  test("naturalLexicalCmp vs String.compareTo — ordering divergence", () {
    // input: ['ß', 'é', '100', 'hello', 'world', '50', '.', 'B!']
    //
    // naturalLexicalCmp:  [., 50, 100, B!, é, hello, ß, world]
    // String.compareTo:   [., B!, hello, world, ß, é, 100, 50]
    //                          ^^^^^^^^^^^^^^^^^^^^^^^^^^^  ^^^^^^
    //                          uppercase before lowercase,  numbers last and reversed
    final input = ["ß", "é", "100", "hello", "world", "50", ".", "B!"];

    final naturalSorted = List<String>.from(input)..sort(naturalLexicalCmp);
    expect(
      naturalSorted,
      equals([".", "50", "100", "B!", "é", "hello", "ß", "world"]),
    );

    final dartSorted = List<String>.from(input)..sort((a, b) => a.compareTo(b));
    expect(
      dartSorted,
      equals([".", "100", "50", "B!", "hello", "world", "ß", "é"]),
    );

    expect(naturalSorted, isNot(equals(dartSorted)));
  });

  test("naturalLexicalCmp vs String.compareTo — numeric ordering", () {
    // naturalLexicalCmp treats embedded numbers by value: 2 < 10 < 20 < 100
    // String.compareTo treats them as characters: "10" < "2" < "20" because '1' < '2'
    final input = [
      "file20.txt",
      "file3.txt",
      "file100.txt",
      "file2.txt",
      "file10.txt",
    ];

    final naturalSorted = List<String>.from(input)..sort(naturalLexicalCmp);
    expect(
      naturalSorted,
      equals([
        "file2.txt",
        "file3.txt",
        "file10.txt",
        "file20.txt",
        "file100.txt",
      ]),
    );

    final dartSorted = List<String>.from(input)..sort((a, b) => a.compareTo(b));
    expect(
      dartSorted,
      equals([
        "file10.txt",
        "file100.txt",
        "file2.txt",
        "file20.txt",
        "file3.txt",
      ]),
    );

    expect(naturalSorted, isNot(equals(dartSorted)));
  });

  test("naturalLexicalCmp vs String.compareTo — case insensitivity", () {
    // naturalLexicalCmp is case-insensitive: Apple, banana, Cherry interleave
    // String.compareTo is case-sensitive: all uppercase before all lowercase
    final input = ["Cherry", "apple", "Banana", "date", "Elderberry"];

    final naturalSorted = List<String>.from(input)..sort(naturalLexicalCmp);
    expect(
      naturalSorted,
      equals(["apple", "Banana", "Cherry", "date", "Elderberry"]),
    );

    final dartSorted = List<String>.from(input)..sort((a, b) => a.compareTo(b));
    expect(
      dartSorted,
      equals(["Banana", "Cherry", "Elderberry", "apple", "date"]),
    );

    expect(naturalSorted, isNot(equals(dartSorted)));
  });

  test("naturalLexicalCmp vs String.compareTo — accent transliteration", () {
    // naturalLexicalCmp folds accents to ASCII: á→a, ö→o, ü→u, ñ→n
    // String.compareTo orders by raw codepoint: accented chars sort after z
    final input = ["über", "apple", "öffnen", "zebra", "ñoño"];

    final naturalSorted = List<String>.from(input)..sort(naturalLexicalCmp);
    expect(
      naturalSorted,
      equals(["apple", "ñoño", "öffnen", "über", "zebra"]),
    );

    final dartSorted = List<String>.from(input)..sort((a, b) => a.compareTo(b));
    expect(
      dartSorted,
      equals(["apple", "zebra", "ñoño", "öffnen", "über"]),
    );

    expect(naturalSorted, isNot(equals(dartSorted)));
  });

  test("naturalLexicalCmp vs String.compareTo — punctuation position", () {
    // '-' is 0x2D, '.' is 0x2E — both non-alnum, raw codepoint order applies
    // naturalLexicalCmp: non-alnum sorts before alnum; among non-alnum, codepoint order
    // String.compareTo: same codepoint order for these two, so same relative order here
    final input = ["beta", ".hidden", "alpha", "-dash", "gamma"];

    final naturalSorted = List<String>.from(input)..sort(naturalLexicalCmp);
    expect(
      naturalSorted,
      equals(["-dash", ".hidden", "alpha", "beta", "gamma"]),
    );

    final dartSorted = List<String>.from(input)..sort((a, b) => a.compareTo(b));
    expect(
      dartSorted,
      equals(["-dash", ".hidden", "alpha", "beta", "gamma"]),
    );

    // both agree here — divergence appears on case, accents, and numbers, not here
  });

  test("naturalLexicalCmp vs String.compareTo — mixed filenames", () {
    // Å → anyascii → "A" → lowercased → "a", so Ångström sorts as "angstrom"
    // IMG/img both → "img", natural numeric: img_2 < IMG_10
    // String.compareTo: Å is U+00C5 (197), sorts after all ASCII chars
    final input = [
      "IMG_10.jpg",
      "img_2.jpg",
      "Ångström.txt",
      "README.md",
      "changelog-1.txt",
      "changelog-10.txt",
      "changelog-2.txt",
      ".gitignore",
    ];

    final naturalSorted = List<String>.from(input)..sort(naturalLexicalCmp);
    expect(
      naturalSorted,
      equals([
        ".gitignore",
        "Ångström.txt",
        "changelog-1.txt",
        "changelog-2.txt",
        "changelog-10.txt",
        "img_2.jpg",
        "IMG_10.jpg",
        "README.md",
      ]),
    );

    final dartSorted = List<String>.from(input)..sort((a, b) => a.compareTo(b));
    expect(
      dartSorted,
      equals([
        ".gitignore",
        "IMG_10.jpg",
        "README.md",
        "changelog-1.txt",
        "changelog-10.txt",
        "changelog-2.txt",
        "img_2.jpg",
        "Ångström.txt",
      ]),
    );

    expect(naturalSorted, isNot(equals(dartSorted)));
  });
}
