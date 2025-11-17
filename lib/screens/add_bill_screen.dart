import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/bill.dart';
import '../models/product.dart';
import '../models/customer.dart';
import '../db/db_helper.dart';
import '../utils/format_utils.dart';
import '../utils/calculation_utils.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/custom_button.dart';
import '../widgets/bill_item_tile.dart';

class AddBillScreen extends StatefulWidget {
  const AddBillScreen({super.key});

  @override
  State<AddBillScreen> createState() => _AddBillScreenState();
}

class _AddBillScreenState extends State<AddBillScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customerNameController = TextEditingController();
  final _customerMobileController = TextEditingController();
  final _productNameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _rateController = TextEditingController();
  final _discountController = TextEditingController();
  final _amountPaidController = TextEditingController();

  List<Map<String, dynamic>> _products = [];
  String _selectedPaymentMethod = 'Cash';
  double _totalAmount = 0.0;
  double _discount = 0.0;
  double _finalAmount = 0.0;
  double _previousDue = 0.0;

  final List<String> _paymentMethods = ['Cash', 'Online', 'Borrow'];

  @override
  void initState() {
    super.initState();
    _customerMobileController.addListener(_loadPreviousDue);
    _customerMobileController.addListener(_loadExistingBill);
  }

  void _loadPreviousDue() async {
    if (_customerMobileController.text.length == 10) {
      Customer? customer = await DBHelper.getCustomerByMobile(_customerMobileController.text);
      setState(() {
        _previousDue = customer?.borrowBalance ?? 0.0;
        _calculateTotal();
      });
    } else {
      setState(() {
        _previousDue = 0.0;
        _calculateTotal();
      });
    }
  }

  void _loadExistingBill() async {
    if (_customerMobileController.text.length == 10) {
      Bill? existingBill = await DBHelper.getLatestBillForCustomer(_customerMobileController.text);
      if (existingBill != null) {
        setState(() {
          _products = existingBill.products.map((p) => {
            'name': p.name,
            'quantity': p.quantity,
            'rate': p.rate,
            'amount': p.amount,
          }).toList();
          _selectedPaymentMethod = existingBill.paymentMethod;
          _discountController.text = existingBill.discount.toString();
          _amountPaidController.text = existingBill.amountPaid.toString();
          _calculateTotal();
        });
      }
    }
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerMobileController.dispose();
    _productNameController.dispose();
    _quantityController.dispose();
    _rateController.dispose();
    _discountController.dispose();
    _amountPaidController.dispose();
    super.dispose();
  }

  void _addProduct() {
    if (_productNameController.text.isNotEmpty &&
        _quantityController.text.isNotEmpty &&
        _rateController.text.isNotEmpty) {
      final quantity = int.tryParse(_quantityController.text) ?? 0;
      final rate = double.tryParse(_rateController.text) ?? 0.0;

      if (quantity > 0 && rate > 0) {
        final product = CalculationUtils.calculateProductAmount(
          _productNameController.text,
          quantity,
          rate,
        );

        setState(() {
          _products.add(product);
          _calculateTotal();
        });

        _productNameController.clear();
        _quantityController.clear();
        _rateController.clear();
      }
    }
  }

  void _removeProduct(int index) {
    setState(() {
      _products.removeAt(index);
      _calculateTotal();
    });
  }

  void _calculateTotal() {
    _totalAmount = CalculationUtils.calculateTotalAmount(_products);
    _discount = double.tryParse(_discountController.text) ?? 0.0;
    _finalAmount = CalculationUtils.calculateFinalAmount(_totalAmount, _discount) + _previousDue;
  }

  void _saveBill() async {
    if (_formKey.currentState!.validate() && _products.isNotEmpty) {
      final uuid = const Uuid();
      final billId = uuid.v4();

      final products = _products.map((p) => Product(
        name: p['name'],
        quantity: p['quantity'],
        rate: p['rate'],
      )).toList();

      double amountPaid = _selectedPaymentMethod == 'Borrow' ? double.tryParse(_amountPaidController.text) ?? 0.0 : 0.0;

      final bill = Bill(
        id: billId,
        customerName: _customerNameController.text,
        customerMobile: _customerMobileController.text,
        products: products,
        totalAmount: _totalAmount,
        discount: _discount,
        paymentMethod: _selectedPaymentMethod,
        createdAt: DateTime.now(),
        amountPaid: amountPaid,
      );

      // Check if there's an existing bill for this customer
      Bill? existingBill = await DBHelper.getLatestBillForCustomer(bill.customerMobile);
      if (existingBill != null) {
        // Update the existing bill instead of creating a new one
        existingBill = existingBill.copyWith(
          products: products,
          totalAmount: _totalAmount,
          discount: _discount,
          paymentMethod: _selectedPaymentMethod,
          amountPaid: amountPaid,
        );
        await DBHelper.updateBill(existingBill);
      } else {
        await DBHelper.insertBill(bill);
      }

      // Update customer borrow balance if Borrow
      if (_selectedPaymentMethod == 'Borrow' && bill.borrowedAmount > 0) {
        Customer? customer = await DBHelper.getCustomerByMobile(bill.customerMobile);
        if (customer == null) {
          customer = Customer(
            id: bill.customerMobile,
            name: bill.customerName,
            mobile: bill.customerMobile,
          );
          await DBHelper.insertCustomer(customer);
        }
        customer = customer.copyWith(borrowBalance: customer.borrowBalance + bill.borrowedAmount);
        await DBHelper.updateCustomer(customer);
      }

      // Update customer borrow balance for previous due
      if (_previousDue > 0) {
        Customer? customer = await DBHelper.getCustomerByMobile(bill.customerMobile);
        if (customer != null) {
          customer = customer.copyWith(borrowBalance: customer.borrowBalance + _previousDue);
          await DBHelper.updateCustomer(customer);
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bill saved successfully!')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Bill'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Customer Details
              Text(
                'Customer Details',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _customerNameController,
                labelText: 'Customer Name',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter customer name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _customerMobileController,
                labelText: 'Mobile Number',
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter mobile number';
                  }
                  if (value.length != 10) {
                    return 'Please enter valid 10-digit mobile number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 32),

              // Add Product Section
              Text(
                'Add Products',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: CustomTextField(
                      controller: _productNameController,
                      labelText: 'Product Name',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 1,
                    child: CustomTextField(
                      controller: _quantityController,
                      labelText: 'Qty',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: CustomTextField(
                      controller: _rateController,
                      labelText: 'Rate',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _addProduct,
                    icon: const Icon(Icons.add_circle, color: Colors.green),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Products List
              if (_products.isNotEmpty) ...[
                Text(
                  'Products',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _products.length,
                  itemBuilder: (context, index) {
                    final product = _products[index];
                    return BillItemTile(
                      product: product,
                      onRemove: () => _removeProduct(index),
                    );
                  },
                ),
              ],

              const SizedBox(height: 32),

              // Payment Details
              Text(
                'Payment Details',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Payment Method Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedPaymentMethod,
                decoration: const InputDecoration(
                  labelText: 'Payment Method',
                  border: OutlineInputBorder(),
                ),
                items: _paymentMethods.map((method) {
                  return DropdownMenuItem(
                    value: method,
                    child: Text(method),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPaymentMethod = value!;
                    if (value != 'Borrow') {
                      _amountPaidController.clear();
                    }
                  });
                },
              ),

              if (_selectedPaymentMethod == 'Borrow') ...[
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _amountPaidController,
                  labelText: 'Amount Paid',
                  keyboardType: TextInputType.number,
                ),
              ],

              const SizedBox(height: 16),

              // Discount
              CustomTextField(
                controller: _discountController,
                labelText: 'Discount (%)',
                keyboardType: TextInputType.number,
                onChanged: (value) {
                  setState(() {
                    _calculateTotal();
                  });
                },
              ),

              const SizedBox(height: 32),

              // Total Summary
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Amount:'),
                          Text(FormatUtils.formatCurrency(_totalAmount)),
                        ],
                      ),
                      if (_previousDue > 0) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Previous Due:'),
                            Text(FormatUtils.formatCurrency(_previousDue)),
                          ],
                        ),
                      ],
                      if (_discount > 0) ...[
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Discount (${_discountController.text}%):'),
                            Text('-${FormatUtils.formatCurrency(_discount)}'),
                          ],
                        ),
                      ],
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Final Amount:',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            FormatUtils.formatCurrency(_finalAmount),
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Save Bill',
                  onPressed: _saveBill,
                  backgroundColor: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
