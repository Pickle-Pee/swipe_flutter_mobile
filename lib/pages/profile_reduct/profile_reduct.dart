// profile_reduct.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:swiper/widgets/app_header.dart';
import 'package:swiper/http/user/user_http.dart';
import 'package:swiper/pages/profile_reduct/city_update.dart';
import 'package:swiper/repositories/profile/profile.dart';

class ProfileReduct extends StatefulWidget {
  final VoidCallback updateVIEW;
  const ProfileReduct({Key? key, required this.updateVIEW}) : super(key: key);

  @override
  State<ProfileReduct> createState() => _ProfileReductState();
}

class _ProfileReductState extends State<ProfileReduct> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _aboutController = TextEditingController();
  final ValueNotifier<int> _charCount = ValueNotifier<int>(0);

  bool _isNameValid = true;
  bool _isLoading = false;
  late DateTime _birthDate;
  int _selectedGender = -1;

  @override
  void initState() {
    super.initState();
    _initializeFields();
    _aboutController.addListener(_updateCharCount);
  }

  void _initializeFields() {
    final userInfo = profileStore.userInfo!;
    _nameController.text = userInfo.firstName;
    _cityController.text = userInfo.cityName;
    _aboutController.text = userInfo.aboutMe;
    _birthDate = DateTime.parse(userInfo.dateOfBirth);
    _selectedGender = userInfo.gender == "male" ? 0 : 1;
    _charCount.value = _aboutController.text.length;
  }

  void _updateCharCount() {
    _charCount.value = _aboutController.text.length;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _aboutController.dispose();
    _charCount.dispose();
    super.dispose();
  }

  Future<void> _saveEditing() async {
    if (_isLoading || _nameController.text.length < 2) {
      setState(() {
        _isNameValid = _nameController.text.length >= 2;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final userInfo = UserInfo(
      aboutMe: _aboutController.text,
      avatarUrl: profileStore.userInfo!.avatarUrl,
      cityName: _cityController.text,
      dateOfBirth: DateFormat("yyyy-MM-dd").format(_birthDate),
      firstName: _nameController.text,
      gender: _selectedGender == 0 ? "male" : "female",
      id: profileStore.userInfo!.id,
      interest: profileStore.userInfo!.interest,
      isFavorite: profileStore.userInfo!.isFavorite,
      isSubscription: profileStore.userInfo!.isSubscription,
      lastName: profileStore.userInfo!.lastName,
      matchPercentage: profileStore.userInfo!.matchPercentage,
      status: profileStore.userInfo!.status,
    );

    final int code = await UserHttp().updateMeInfo(userInfo);
    if (code == 0) {
      profileStore.editMeInfo(userInfo);
      widget.updateVIEW();
      Navigator.pop(context);
    } else {
      // Обработка ошибки при обновлении информации
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Ошибка при сохранении изменений")),
      );
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _selectBirthDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime(1960),
      lastDate: DateTime.now().subtract(const Duration(days: 6570)), // 18 лет
      initialDate: _birthDate,
    );
    if (pickedDate != null && pickedDate != _birthDate) {
      setState(() {
        _birthDate = pickedDate;
      });
    }
  }

  void _selectCity() async {
    final String? selectedCity = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CityUpdate(
          city: _cityController.text,
          updateCity: (String city) => _cityController.text = city,
        ),
      ),
    );
    if (selectedCity != null) {
      setState(() {
        _cityController.text = selectedCity;
      });
    }
  }

  void _selectGender(int gender) {
    setState(() {
      _selectedGender = gender;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60.0),
        child: AppHeader(
          title: "Редактировать профиль",
          leading: IconButton(
            icon: SvgPicture.asset(
              "assets/svg/back.svg",
              color: Colors.black,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              _buildNameField(),
              const SizedBox(height: 20),
              _buildCityField(),
              const SizedBox(height: 20),
              _buildDateOfBirthField(),
              const SizedBox(height: 20),
              _buildGenderSection(),
              const SizedBox(height: 20),
              _buildAboutField(),
              const SizedBox(height: 20),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextField(
      controller: _nameController,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: "Имя",
        labelStyle: const TextStyle(
          fontWeight: FontWeight.bold, // Сделать подпись жирной
        ),
        errorText: _isNameValid ? null : "Длина имени должна быть больше 1",
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      onChanged: (value) {
        if (!_isNameValid && value.length >= 2) {
          setState(() {
            _isNameValid = true;
          });
        }
      },
    );
  }

  Widget _buildCityField() {
    return GestureDetector(
      onTap: _selectCity,
      child: AbsorbPointer(
        child: TextField(
          controller: _cityController,
          decoration: InputDecoration(
            labelText: "Город",
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold, // Сделать подпись жирной
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateOfBirthField() {
    return GestureDetector(
      onTap: _selectBirthDate,
      child: AbsorbPointer(
        child: TextField(
          decoration: InputDecoration(
            labelText: "Дата рождения",
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold, // Сделать подпись жирной
            ),
            hintText: DateFormat("dd MMMM yyyy", 'ru_RU').format(_birthDate),
            suffixIcon: const Icon(Icons.calendar_today),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGenderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Гендер",
          style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold), // Жирный шрифт
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _buildGenderOption("Мужчина", 0),
            const SizedBox(width: 20),
            _buildGenderOption("Женщина", 1),
          ],
        ),
      ],
    );
  }

  Widget _buildGenderOption(String text, int value) {
    final bool isSelected = _selectedGender == value;
    final Color selectedColor = value == 0
        ? const Color.fromRGBO(0, 154, 218, 1) // Синий
        : const Color.fromRGBO(230, 40, 133, 1); // Розовый

    return Expanded(
      child: GestureDetector(
        onTap: () => _selectGender(value),
        child: Container(
          height: 50,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white, // Оставляем фон белым
            border: Border.all(
              color: isSelected ? selectedColor : Colors.grey,
              width: 2, // Толщина рамки
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: isSelected ? selectedColor : Colors.black,
              fontSize: 16,
              fontWeight: FontWeight.w500, // Сделать текст жирным
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAboutField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _aboutController,
          maxLines: null,
          maxLength: 180,
          decoration: InputDecoration(
            labelText: "Обо мне",
            labelStyle: const TextStyle(
              fontWeight: FontWeight.bold, // Сделать подпись жирной
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            counterText: '', // Скрыть стандартный счетчик символов
          ),
        ),
        ValueListenableBuilder<int>(
          valueListenable: _charCount,
          builder: (context, count, child) {
            return Align(
              alignment: Alignment.centerRight,
              child: Text(
                "$count/180",
                style: const TextStyle(color: Colors.grey),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: _saveEditing,
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(50),
        backgroundColor: const Color.fromARGB(255, 106, 42, 158),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: _isLoading
          ? const CircularProgressIndicator(color: Colors.white)
          : const Text(
              "Сохранить изменения",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.white, // Сделать текст белым
              ),
            ),
    );
  }
}
