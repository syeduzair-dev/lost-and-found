class EmailService {

  String generate(
    String studentId,
  ) {

    final clean =
        studentId
            .replaceAll('-', '')
            .toUpperCase();

    return "$clean@stu.smiu.edu.pk";
  }
}