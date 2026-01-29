import 'package:flutter/foundation.dart';

extension ValueEx on ValueNotifier<bool> {
  void toggle() => value = !value;
  void truthy() => value = true;
  void falsey() => value = false;

  Future<T> waitUntil<T>(Future<T> Function() fn) async {
    try {
      truthy();
      final res = await fn();
      falsey();
      return res;
    } catch (e) {
      falsey();
      rethrow;
    }
  }
}

extension ValueTEx<T> on ValueNotifier<T> {
  void set(T value) => this.value = value;
}

extension EnumByName<T extends Enum> on Iterable<T> {
  T? tryByName(dynamic name) {
    try {
      if (name is T) return name;
      if (name is String) return byName(name);
    } catch (e) {
      return null;
    }
    return null;
  }
}

extension IntEx on int {
  String formatBytes() {
    final bytes = this;
    if (bytes < 1024) {
      return '$bytes B';
    }
    final kb = bytes / 1024;
    if (kb < 1024) {
      return '${kb.toStringAsFixed(1)} KB';
    }
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(1)} MB';
  }
}
