import 'package:get/get.dart';

import 'package:finlog_fe/core/network/api_exceptions.dart';

class FormErrorState {
  final RxMap<String, String> fields = <String, String>{}.obs;
  final RxString message = ''.obs;

  bool get hasFieldErrors => fields.isNotEmpty;
  bool get hasErrors => fields.isNotEmpty || message.value.isNotEmpty;

  String? operator [](String field) => fields[field];

  void clear() {
    fields.clear();
    message.value = '';
  }

  void clearField(String field) {
    if (fields.containsKey(field)) {
      fields.remove(field);
    }
  }

  void setField(String field, String value) {
    fields[field] = value;
  }

  void apply(ApiException error) {
    fields.clear();
    error.errors.forEach((field, messages) {
      if (messages.isNotEmpty) {
        fields[field] = messages.first;
      }
    });
    message.value = fields.isEmpty ? error.displayMessage : '';
  }

  void applyMessage(String value) {
    fields.clear();
    message.value = value;
  }
}
