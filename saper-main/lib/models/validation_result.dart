class ValidationResult {
  const ValidationResult._(this.isValid, this.message);

  const ValidationResult.valid() : this._(true, null);

  const ValidationResult.invalid(String message) : this._(false, message);

  final bool isValid;
  final String? message;
}
