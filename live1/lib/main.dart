import 'dart:convert';

enum PricingType { fixed, weightBased, timeBased }

enum PaymentMethod { cash, card, esewa, khalti }

class MenuItem {
  String name;
  PricingType pricingType;
  double price;
  double? weight; //for weight based items only
  double? timeDiscount; //time based discounting

  MenuItem.fixed(this.name, this.price)
    : pricingType = PricingType.fixed,
      weight = null,
      timeDiscount = null;

  MenuItem.weight(this.name, this.price, this.weight)
    : pricingType = PricingType.weightBased,
      timeDiscount = null;

  MenuItem.timeBased(this.name, this.price, this.timeDiscount)
    : pricingType = PricingType.timeBased,
      weight = null;

  double getFinalPrice() {
    if (pricingType == PricingType.fixed) return price;
    if (pricingType == PricingType.weightBased) return price * (weight ?? 1);
    if (pricingType == PricingType.timeBased) {
      return price - (price * (timeDiscount ?? 0));
    }
    return price;
  }
}

class TaxCalculator {
  double flatTaxRate = 0.13;
  double calculateTaxFlat(double amount) => amount * flatTaxRate;
  double calculateTaxSlab(double amount, double slabRate) => amount * slabRate;
  double calculateInclusiveTax(double totalPrice, double taxRate) {
    return totalPrice - (totalPrice / (1 + taxRate));
  }
}

class DiscountManager {
  double percentageDiscount(double amount, double percent) =>
      amount - (amount * percent);

  double fixedDiscount(double amount, double discountAmount) =>
      amount - discountAmount;
  double conditionalDiscount(double amount, double minOrder, double off) {
    if (amount >= minOrder) return amount - off;
    return amount;
  }

  double promoCode(String code, double amount) {
    if (code == "SAVE10") return amount * 0.90;
    return amount;
  }
}

class Order {
  List<MenuItem> items = [];
  double subtotal = 0;
  double tax = 0;
  double total = 0;

  TaxCalculator taxCalc = TaxCalculator();
  DiscountManager discount = DiscountManager();

  void addItem(MenuItem item) {
    items.add(item);
    subtotal += item.getFinalPrice();
  }
git 
  void applyTaxFlat() {
    tax = taxCalc.calculateTaxFlat(subtotal);
    total = subtotal + tax;
  }

  void applyDiscountPercentage(double percent) {
    subtotal = discount.percentageDiscount(subtotal, percent);
  }

  void applyPromo(String code) {
    subtotal = discount.promoCode(code, subtotal);
  }

  Map<String, dynamic> generateDigitalReceipt() {
    return {
      "items": items
          .map((item) => {"name": item.name, "price": item.getFinalPrice()})
          .toList(),
      "subtotal": subtotal,
      "tax": tax,
      "total": total,
    };
  }

  String generateKitchenCopy() {
    return items.map((e) => "- ${e.name}").join("\n");
  }
}

void main() {
  Order order = Order();
  //fixed price
  order.addItem(MenuItem.fixed("Coke ", 80));
  // weight based
  order.addItem(MenuItem.weight("mutton", 1460, 0.9));
  //time based pricing (20% off)
  order.addItem(MenuItem.timeBased("Cake", 550, 0.20));
  //Apply Discount
  order.applyDiscountPercentage(0.10); //10% discount

  //Apply promo code
  order.applyPromo("SAVE20");
  //Apply tax
  order.applyTaxFlat();
  //Generate Receipts
  print("---Customer Receipt---");
  print(jsonEncode(order.generateDigitalReceipt()));
  print("\n ---KITCHEN COPY---");
  print(order.generateKitchenCopy());
}
