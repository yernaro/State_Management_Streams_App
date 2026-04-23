import 'dart:async';

class TaskEventService {
  final StreamController<String> _controller = StreamController<String>.broadcast();

  Stream<String> get taskEvents => _controller.stream;

  void emit(String message) {
    if (!_controller.isClosed) {
      _controller.add(message);
    }
  }

  void emitError() {
    if (!_controller.isClosed) {
      _controller.addError('Stream error: unable to deliver a live update.');
    }
  }

  void dispose() {
    _controller.close();
  }
}
