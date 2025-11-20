import 'package:flutter/material.dart';
import '../models/survey_model.dart';
import '../services/database_service.dart';
import '../widgets/rating_widget.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/submit_button.dart';

class SurveyScreen extends StatefulWidget {
  const SurveyScreen({Key? key}) : super(key: key);

  @override
  State<SurveyScreen> createState() => _SurveyScreenState();
}

class _SurveyScreenState extends State<SurveyScreen> {
  final DatabaseService _databaseService = DatabaseService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _feedbackController = TextEditingController();

  double _rating = 3.0;
  String _selectedService = 'General';
  bool _isLoading = false;

  final List<String> _serviceTypes = [
    'General',
    'Technical Support',
    'Customer Service',
    'Product Quality',
    'Delivery Service',
    'Billing Issue'
  ];

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Feedback Form'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              _buildHeader(),

              // Name Field
              CustomTextField(
                labelText: 'Full Name *',
                hintText: 'Enter your full name',
                controller: _nameController,
                keyboardType: TextInputType.name,
                errorText: _validateName(_nameController.text),
              ),

              // Email Field
              CustomTextField(
                labelText: 'Email Address *',
                hintText: 'Enter your email address',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                errorText: _validateEmail(_emailController.text),
              ),

              // Rating
              RatingWidget(
                initialRating: _rating,
                onRatingChanged: (rating) {
                  setState(() {
                    _rating = rating;
                  });
                },
                title: 'Overall Satisfaction Rating *',
              ),

              // Service Type
              _buildServiceTypeDropdown(),

              // Feedback
              CustomTextField(
                labelText: 'Your Feedback *',
                hintText: 'Please share your detailed feedback...',
                controller: _feedbackController,
                keyboardType: TextInputType.multiline,
                maxLines: 5,
                errorText: _validateFeedback(_feedbackController.text),
              ),

              // Submit Button
              const SizedBox(height: 24),
              SubmitButton(
                text: 'Submit Feedback',
                onPressed: _submitForm,
                isLoading: _isLoading,
              ),

              // Additional Info
              _buildAdditionalInfo(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'We Value Your Feedback',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        SizedBox(height: 8),
        Text(
          'Please take a moment to share your experience with us. Your feedback helps us improve our services.',
          style: TextStyle(
            fontSize: 16,
            color: Colors.black54,
          ),
        ),
        SizedBox(height: 24),
      ],
    );
  }

  Widget _buildServiceTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Service Type *',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButton<String>(
            value: _selectedService,
            isExpanded: true,
            underline: const SizedBox(),
            items: _serviceTypes.map((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedService = newValue!;
              });
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildAdditionalInfo() {
    return const Padding(
      padding: EdgeInsets.only(top: 16),
      child: Text(
        '* Required fields',
        style: TextStyle(
          fontSize: 14,
          color: Colors.red,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  String? _validateName(String value) {
    if (value.isEmpty) {
      return 'Please enter your name';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters long';
    }
    return null;
  }

  String? _validateEmail(String value) {
    if (value.isEmpty) {
      return 'Please enter your email';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validateFeedback(String value) {
    if (value.isEmpty) {
      return 'Please enter your feedback';
    }
    if (value.length < 10) {
      return 'Feedback must be at least 10 characters long';
    }
    return null;
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final survey = SurveyModel(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          rating: _rating,
          serviceType: _selectedService,
          feedback: _feedbackController.text.trim(),
          timestamp: DateTime.now(),
        );

        await _databaseService.insertSurvey(survey);

        _showSuccessDialog();
        _resetForm();

      } catch (e) {
        _showErrorDialog('Failed to submit feedback: $e');
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Thank You!',
          style: TextStyle(color: Colors.green),
        ),
        content: const Text('Your feedback has been submitted successfully.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Error',
          style: TextStyle(color: Colors.red),
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _resetForm() {
    _nameController.clear();
    _emailController.clear();
    _feedbackController.clear();
    setState(() {
      _rating = 3.0;
      _selectedService = 'General';
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }
}