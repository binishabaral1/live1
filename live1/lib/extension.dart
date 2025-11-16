void main() {
  String motivation = "my name is xyz";
  motivation = motivation.capitalizeFirstLetter();
  print(motivation);

  String name = "binisha";
  name = name.capitalizeFirstLetter();
  print(name);
  
}

extension CapitalizeFirstLetter on String {
  String capitalizeFirstLetter() {
    return this[0].toUpperCase() + this.substring(1);
  }
}
