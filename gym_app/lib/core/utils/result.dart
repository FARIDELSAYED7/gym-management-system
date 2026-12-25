sealed class Result<T> {
  const Result();
  R when<R>({required R Function(T data) ok, required R Function(String message) err});
}
class Ok<T> extends Result<T> {
  final T data;
  const Ok(this.data);
  @override
  R when<R>({required R Function(T data) ok, required R Function(String message) err}) => ok(data);
}
class Err<T> extends Result<T> {
  final String message;
  const Err(this.message);
  @override
  R when<R>({required R Function(T data) ok, required R Function(String message) err}) => err(message);
}
