import 'package:lexical_sort/src/_alnum_data.dart';

/// Returns true if [codepoint] is considered alphanumeric according to
/// Rust's `char::is_alphanumeric()`, using a precomputed set generated
/// from the Rust standard library.
bool isAlphanumeric(int codepoint) {
  return alphanumericCodepoints.contains(codepoint);
}
