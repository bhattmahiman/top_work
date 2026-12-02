import 'package:flutter/material.dart';

class DeliveryAddressScreen extends StatefulWidget {
  const DeliveryAddressScreen({super.key});

  @override
  State<DeliveryAddressScreen> createState() => _DeliveryAddressScreenState();
}

class _DeliveryAddressScreenState extends State<DeliveryAddressScreen> {
  final _formKey = GlobalKey<FormState>();

  TextEditingController _flatNumberController = TextEditingController();
  TextEditingController _areaController = TextEditingController();
  TextEditingController _cityController = TextEditingController();
  TextEditingController _landmarkController = TextEditingController();
  TextEditingController _phoneNumberController = TextEditingController();

  String? submittedAddress;
  String? submittedPhone;

  void submitForm() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        submittedAddress = [
          _flatNumberController.text.trim(),
          _areaController.text.trim(),
          _cityController.text.trim(),
          _landmarkController.text.trim(),
        ].where((part) => part.isNotEmpty).join(', ');

        submittedPhone = _phoneNumberController.text.trim();
      });
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    _flatNumberController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _landmarkController.dispose();
    _phoneNumberController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Delivery Address"),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Address Details",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepOrange,
                ),
              ),
              TextFormField(
                controller: _flatNumberController,
                decoration: InputDecoration(
                  hintText: "Flat/house Number,floor,building *",
                  labelText: "Flat/house Number,floor,building *",
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "please enter Flat/house Number,floor,building name";
                  }
                  return null;
                },
              ),

              SizedBox(height: 10),

              TextFormField(
                controller: _areaController,
                decoration: InputDecoration(
                  hintText: "Area/Sector/locality",
                  labelText: "Area/Sector/locality",
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "please enter Area/Sector/locality";
                  }
                  return null;
                },
              ),

              SizedBox(height: 10),

              TextFormField(
                controller: _cityController,
                decoration: InputDecoration(
                  hintText: "City",
                  labelText: "City",
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "please enter City";
                  }
                  return null;
                },
              ),

              SizedBox(height: 10),

              TextFormField(
                controller: _landmarkController,
                decoration: InputDecoration(
                  hintText: "Nearby Landmark",
                  labelText: "Nearby Landmark",
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "please enter Nearby Landmark";
                  }
                  return null;
                },
              ),

              SizedBox(height: 10),

              TextFormField(
                controller: _phoneNumberController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: "Enter 10 digit phone number",
                  labelText: "Phone Number",
                ),
                validator: (value) {
                  if (value == null ||
                      !RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
                    return "Phone number must contain 10 digits";
                  }
                  return null;
                },
              ),

              SizedBox(height: 25),

              ElevatedButton(
                onPressed: () {
                  submitForm();
                },
                child: Text("Submit"),
              ),

              SizedBox(height: 20),

              if (submittedAddress != null && submittedPhone != null)
                Card(
                  elevation: 3,
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Delivery Address Summary",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepOrange,
                          ),
                        ),
                        SizedBox(height: 15),
                        Text("Address: $submittedAddress"),
                        SizedBox(height: 10),
                        Text("Phone Number: $submittedPhone"),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
