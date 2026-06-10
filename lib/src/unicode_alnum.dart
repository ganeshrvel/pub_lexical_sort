import 'package:lexical_sort/src/_alnum_data.dart';

bool isAlphanumeric(int codepoint) {
  return alphanumericCodepoints.contains(codepoint);
}
