abstract class UseCase<IN, OUT> {
  OUT call(IN params);
}

abstract class AsyncUseCase<IN, OUT> {
  Future<OUT> call(IN params);
}

final class NoParams {
  const NoParams();
}
