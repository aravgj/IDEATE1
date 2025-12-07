import 'package:flutter/material.dart';
import '../widgets/confetti_widget.dart';

class SubmitHeroScreen extends StatefulWidget {
  const SubmitHeroScreen({super.key});

  @override
  State<SubmitHeroScreen> createState() => _SubmitHeroScreenState();
}

class _SubmitHeroScreenState extends State<SubmitHeroScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final ConfettiController _confettiController = ConfettiController();

  // Form controllers
  final _heroNameController = TextEditingController();
  final _professionController = TextEditingController();
  final _locationController = TextEditingController();
  final _storyController = TextEditingController();
  final _impactController = TextEditingController();
  final _submitterNameController = TextEditingController();
  final _submitterEmailController = TextEditingController();

  bool _isSubmitting = false;
  bool _isSubmitted = false;
  int _currentStep = 0;

  // Animation
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _heroNameController.dispose();
    _professionController.dispose();
    _locationController.dispose();
    _storyController.dispose();
    _impactController.dispose();
    _submitterNameController.dispose();
    _submitterEmailController.dispose();
    _animationController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _nextStep() {
    // Validate current step before proceeding
    if (_formKey.currentState?.validate() ?? false) {
      if (_currentStep < 2) {
        setState(() {
          _currentStep++;
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all required fields'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSubmitting = true;
      });

      // Simulate network delay
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _isSubmitting = false;
        _isSubmitted = true;
      });

      _confettiController.play();
    }
  }

  void _resetForm() {
    setState(() {
      _isSubmitted = false;
      _currentStep = 0;
      _heroNameController.clear();
      _professionController.clear();
      _locationController.clear();
      _storyController.clear();
      _impactController.clear();
      _submitterNameController.clear();
      _submitterEmailController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ConfettiWidget(
      controller: _confettiController,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            "Submit a Hero",
            style: TextStyle(color: Colors.white),
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1a237e),
                Color(0xFF4a148c),
                Color(0xFF311b92),
              ],
            ),
          ),
          child: SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: _isSubmitted ? _buildSuccessScreen() : _buildForm(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessScreen() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Success icon
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.green,
                  width: 3,
                ),
              ),
              child: const Icon(
                Icons.check,
                color: Colors.green,
                size: 60,
              ),
            ),

            const SizedBox(height: 32),

            const Text(
              "Thank You! 🎉",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 16),

            Text(
              "Your hero submission has been received!\nWe'll review it and add it to our collection.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.8),
                height: 1.6,
              ),
            ),

            const SizedBox(height: 40),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _resetForm,
                    icon: const Icon(Icons.add),
                    label: const Text("Submit Another"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.home),
                    label: const Text("Go Home"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      children: [
        // Progress indicator
        _buildProgressIndicator(),

        // Form content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildCurrentStep(),
              ),
            ),
          ),
        ),

        // Navigation buttons
        _buildNavigationButtons(),
      ],
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Step indicators
          Row(
            children: List.generate(3, (index) {
              final isActive = index <= _currentStep;
              final isCurrent = index == _currentStep;

              return Expanded(
                child: Row(
                  children: [
                    // Circle
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isActive
                            ? Colors.purple
                            : Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isCurrent
                              ? Colors.purpleAccent
                              : Colors.transparent,
                          width: 3,
                        ),
                        boxShadow: isCurrent
                            ? [
                                BoxShadow(
                                  color: Colors.purple.withOpacity(0.5),
                                  blurRadius: 10,
                                ),
                              ]
                            : null,
                      ),
                      child: Center(
                        child: isActive && !isCurrent
                            ? const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 18,
                              )
                            : Text(
                                "${index + 1}",
                                style: TextStyle(
                                  color: isActive
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.5),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    // Line
                    if (index < 2)
                      Expanded(
                        child: Container(
                          height: 3,
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            color: index < _currentStep
                                ? Colors.purple
                                : Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),

          const SizedBox(height: 12),

          // Step labels - Better spacing and alignment
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "Hero Info",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _currentStep >= 0
                        ? Colors.white
                        : Colors.white.withOpacity(0.5),
                    fontSize: 13,
                    fontWeight:
                        _currentStep == 0 ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  "Story",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _currentStep >= 1
                        ? Colors.white
                        : Colors.white.withOpacity(0.5),
                    fontSize: 13,
                    fontWeight:
                        _currentStep == 1 ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  "Review",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _currentStep >= 2
                        ? Colors.white
                        : Colors.white.withOpacity(0.5),
                    fontSize: 13,
                    fontWeight:
                        _currentStep == 2 ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildStep1();
      case 1:
        return _buildStep2();
      case 2:
        return _buildStep3();
      default:
        return _buildStep1();
    }
  }

  Widget _buildStep1() {
    return Column(
      key: const ValueKey("step1"),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          "👤 Hero Information",
          "Tell us about the hero you want to nominate",
        ),

        const SizedBox(height: 24),

        _buildTextField(
          controller: _heroNameController,
          label: "Hero's Name",
          hint: "Enter the hero's full name",
          icon: Icons.person,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Please enter the hero's name";
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        _buildTextField(
          controller: _professionController,
          label: "Profession",
          hint: "e.g., Nurse, Teacher, Sanitation Worker",
          icon: Icons.work,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Please enter the profession";
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        _buildTextField(
          controller: _locationController,
          label: "Location",
          hint: "City, Country",
          icon: Icons.location_on,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Please enter the location";
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      key: const ValueKey("step2"),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          "📖 Their Story",
          "Share what makes this person a hero",
        ),

        const SizedBox(height: 24),

        _buildTextField(
          controller: _storyController,
          label: "The Story",
          hint: "Tell us about their heroic actions or dedication...",
          icon: Icons.auto_stories,
          maxLines: 6,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Please share their story";
            }
            if (value.length < 50) {
              return "Please write at least 50 characters";
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        _buildTextField(
          controller: _impactController,
          label: "Impact Made",
          hint: "How did they impact their community or people around them?",
          icon: Icons.emoji_events,
          maxLines: 4,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return "Please describe the impact";
            }
            return null;
          },
        ),

        const SizedBox(height: 16),

        // Tips card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Colors.blue.withOpacity(0.3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.lightbulb, color: Colors.blue, size: 20),
                  SizedBox(width: 8),
                  Text(
                    "Tips for a Great Story",
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildTip("Be specific about what they did"),
              _buildTip("Include numbers if possible (e.g., helped 100 people)"),
              _buildTip("Explain why their work matters"),
              _buildTip("Share any challenges they overcame"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      key: const ValueKey("step3"),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          "✓ Review & Submit",
          "Please review the information before submitting",
        ),

        const SizedBox(height: 24),

        // Hero info summary
        _buildSummaryCard(
          "👤 Hero Information",
          [
            "Name: ${_heroNameController.text.isEmpty ? '(Not entered)' : _heroNameController.text}",
            "Profession: ${_professionController.text.isEmpty ? '(Not entered)' : _professionController.text}",
            "Location: ${_locationController.text.isEmpty ? '(Not entered)' : _locationController.text}",
          ],
        ),

        const SizedBox(height: 16),

        // Story summary
        _buildSummaryCard(
          "📖 Story Details",
          [
            "Story: ${_storyController.text.isEmpty ? '(Not entered)' : '${_storyController.text.length} characters'}",
            "Impact: ${_impactController.text.isEmpty ? '(Not entered)' : '${_impactController.text.length} characters'}",
          ],
        ),

        const SizedBox(height: 24),

        // Your info section (optional)
        _buildSectionHeader(
          "📧 Your Information (Optional)",
          "So we can contact you if we have questions",
        ),

        const SizedBox(height: 16),

        _buildTextField(
          controller: _submitterNameController,
          label: "Your Name",
          hint: "Enter your name",
          icon: Icons.person_outline,
        ),

        const SizedBox(height: 16),

        _buildTextField(
          controller: _submitterEmailController,
          label: "Your Email",
          hint: "Enter your email",
          icon: Icons.email,
          keyboardType: TextInputType.emailAddress,
        ),

        const SizedBox(height: 24),

        // Agreement checkbox
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.orange.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.info, color: Colors.orange, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  "By submitting, you confirm this story is true and you have permission to share it.",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.white.withOpacity(0.4),
            ),
            prefixIcon: Icon(
              icon,
              color: Colors.purple.shade300,
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Colors.purple,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Colors.red,
                width: 2,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Colors.red,
                width: 2,
              ),
            ),
            errorStyle: const TextStyle(color: Colors.redAccent),
          ),
        ),
      ],
    );
  }

  Widget _buildTip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle,
            color: Colors.blue.shade300,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        border: Border(
          top: BorderSide(
            color: Colors.white.withOpacity(0.1),
          ),
        ),
      ),
      child: Row(
        children: [
          // Back button
          if (_currentStep > 0)
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _previousStep,
                icon: const Icon(Icons.arrow_back),
                label: const Text("Back"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

          if (_currentStep > 0) const SizedBox(width: 12),

          // Next/Submit button
          Expanded(
            flex: _currentStep == 0 ? 1 : 1,
            child: ElevatedButton.icon(
              onPressed: _isSubmitting
                  ? null
                  : (_currentStep < 2 ? _nextStep : _submitForm),
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      _currentStep < 2 ? Icons.arrow_forward : Icons.send,
                    ),
              label: Text(
                _isSubmitting
                    ? "Submitting..."
                    : (_currentStep < 2 ? "Next" : "Submit Hero"),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(String title, List<String> items) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green.shade300, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 13,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}