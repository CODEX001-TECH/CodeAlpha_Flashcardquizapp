class Flashcard {
  final String id;
  final String question;
  final String answer;
  final String? category;

  Flashcard({
    required this.id,
    required this.question,
    required this.answer,
    this.category,
  });

  Flashcard copyWith({
    String? id,
    String? question,
    String? answer,
    String? category,
  }) {
    return Flashcard(
      id: id ?? this.id,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'question': question,
      'answer': answer,
      'category': category,
    };
  }

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      id: json['id'] as String,
      question: json['question'] as String,
      answer: json['answer'] as String,
      category: json['category'] as String?,
    );
  }
}
