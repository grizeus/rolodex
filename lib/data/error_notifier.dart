import 'package:flutter_riverpod/flutter_riverpod.dart';

class UIError {
  final String message;
  final String? title;

  UIError(this.message, {this.title});
}

class UIErrorNotifier extends Notifier<UIError?> {
  @override
  UIError? build() {
    return null;
  }

  void showError(String message, {String? title}) {
    state = UIError(message, title: title);
  }

  void clearError() {
    state = null;
  }
}

final uiErrorProvider = NotifierProvider<UIErrorNotifier, UIError?>(() {
  return UIErrorNotifier();
});
