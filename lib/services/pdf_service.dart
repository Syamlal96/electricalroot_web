import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../data/models/project_model.dart';
import 'package:intl/intl.dart';
import '../data/models/boq_analysis_model.dart';
import '../data/models/asset_model.dart';
import '../data/models/labor_model.dart';
import '../data/models/labor_attendance_model.dart';
import '../data/models/company_profile_model.dart';
import '../data/models/transaction_model.dart';
import '../services/storage_service.dart';
import '../utils/financial_year_helper.dart';
import 'package:flutter/services.dart' show rootBundle;

class PdfService {

  static Future<pw.ImageProvider?> _loadLogo() async {
    try {
      final data = await rootBundle.load('assets/images/logo.png');
      return pw.MemoryImage(data.buffer.asUint8List());
    } catch (e) {
      return null;
    }
  }
  
  // Helper to build consistent header
  static pw.Widget _buildHeader(pw.Context context, pw.ImageProvider? logo, String title, CompanyProfileModel profile) {
    return pw.Column(
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            logo != null 
              ? pw.Container(
                  width: 60,
                  height: 60,
                  child: pw.Image(logo),
                )
              : pw.Container( // Fallback if logo fails
                  width: 60,
                  height: 60,
                  alignment: pw.Alignment.center,
                  decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
                  child: pw.Text("ER", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.grey500)),
                ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text("ELECTRICALROOT", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18, color: PdfColors.blue900)),
                pw.Text("The Complete Electrical Lifecycle", style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                pw.Text("Licensed Electrical Contractor", style: const pw.TextStyle(fontSize: 10)),
                pw.Text("UDYAM-KL-13-0096281", style: pw.TextStyle(fontSize: 10, color: PdfColors.blue700, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 3),
                pw.Text("Email: ${profile.emailId}", style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                pw.Text("Mob: +91 ${profile.phoneNumber}", style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
                pw.SizedBox(height: 5),
                pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
              ],
            )
          ]
        ),
        pw.SizedBox(height: 10),
        pw.Divider(color: PdfColors.blue900, thickness: 1),
        pw.SizedBox(height: 20),
      ]
    );
  }




  static Future<void> generateSubContractInvoice(ProjectModel project) async {
    final pdf = pw.Document();
    final subDetails = project.subContractDetails;
    if (subDetails == null) return;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(child: pw.Text("INVOICE", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 24))),
              pw.SizedBox(height: 20),
              pw.Text("From: ELECTRICALROOT"),
              pw.Text("To: ${subDetails.mainContractorName}"),
              pw.SizedBox(height: 10),
              pw.Text("Work ID: ${subDetails.uniqueWorkId}"),
              pw.Text("Project: ${project.name}"),
              pw.Text("Date: ${DateFormat('dd-MM-yyyy').format(DateTime.now())}"),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                context: context,
                data: <List<String>>[
                  <String>['Description', 'Amount'],
                  <String>['Work Completed', 'Rs. ${subDetails.totalCompleted.toStringAsFixed(2)}'],
                  <String>['Balance Remaining', 'Rs. ${subDetails.balanceAmount.toStringAsFixed(2)}'],
                ],
              ),
              pw.SizedBox(height: 40),
              pw.Text("Authorized Signature"),
              pw.Text("ELECTRICALROOT"),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> generateExperienceLetterRequest(ProjectModel project) async {
    final pdf = pw.Document();
    final subDetails = project.subContractDetails;
    if (subDetails == null) return;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Date: ${DateFormat('dd-MM-yyyy').format(DateTime.now())}"),
              pw.SizedBox(height: 20),
              pw.Text("To,"),
              pw.Text("${subDetails.mainContractorName}"),
              pw.SizedBox(height: 20),
              pw.Text("Sub: Request for Experience Certificate - Reg"),
              pw.Text("Ref: Work ID: ${subDetails.uniqueWorkId}"),
              pw.SizedBox(height: 20),
              pw.Text("Sir/Madam,"),
              pw.SizedBox(height: 10),
              pw.Paragraph(
                text: "We, ELECTRICALROOT, have successfully completed the work '${project.name}' (Work ID: ${subDetails.uniqueWorkId}) as per the sub-contract agreement. The work was completed to your satisfaction.",
              ),
              pw.SizedBox(height: 10),
              pw.Paragraph(
                text: "We kindly request you to issue an Experience Certificate for the work completed by us. This certificate will be valuable for our future endeavors.",
              ),
              pw.SizedBox(height: 40),
              pw.Text("Thanking you,"),
              pw.SizedBox(height: 40),
              pw.Text("Yours Faithfully,"),
              pw.Text("For ELECTRICALROOT"),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> generateWiringWorkInvoice(ProjectModel project) async {
    final pdf = pw.Document();
    final wiringDetails = project.wiringWorkDetails;
    if (wiringDetails == null) return;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(child: pw.Text("INVOICE", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 24))),
              pw.SizedBox(height: 20),
              pw.Text("From: ELECTRICALROOT"),
              pw.Text("To: ${project.clientName}"),
              pw.SizedBox(height: 10),
              pw.Text("Work ID: ${wiringDetails.uniqueWorkId}"),
              pw.Text("Project: ${project.name}"),
              pw.Text("Work Type: ${wiringDetails.workType == WiringWorkType.newInstallation ? 'New Installation' : 'Maintenance'}"),
              pw.Text("Date: ${DateFormat('dd-MM-yyyy').format(DateTime.now())}"),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                context: context,
                data: <List<String>>[
                  <String>['Description', 'Amount'],
                  <String>['${project.name} - ${wiringDetails.workType == WiringWorkType.newInstallation ? 'New Installation' : 'Maintenance'}', 'Rs. ${project.estimatedAmount.toStringAsFixed(2)}'],
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Text("Total Amount: Rs. ${project.estimatedAmount.toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
              pw.SizedBox(height: 40),
              pw.Text("Authorized Signature"),
              pw.Text("ELECTRICALROOT"),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> generateMaterialSupplyInvoice({
    required String toAddress,
    required DateTime date,
    required List<dynamic> items,
    required CompanyProfileModel companyProfile,
  }) async {
    final pdf = pw.Document();
    
    final logo = await _loadLogo();

    double totalAmount = items.fold(0.0, (sum, item) => sum + (item['quantity'] * item['rate']));

    // Generate Invoice Number
    final invoiceNumber = await _generateDocumentNumber('ER/INV');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildAdvancedHeader(context, logo, "Material Supply Invoice", invoiceNumber, companyProfile),
              
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text("Billed To:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Container(width: 200, child: pw.Text(toAddress)),
                    ]
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text("Date: ${DateFormat('dd-MM-yyyy').format(date)}"),
                      // Invoice Number handled in header now
                    ]
                  ),
                ]
              ),

              pw.SizedBox(height: 30),

              pw.Table.fromTextArray(
                context: context,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
                headers: ['Description', 'Qty', 'Rate', 'Total'],
                data: items.map((item) => [
                  item['description'],
                  item['quantity'].toString(),
                  'Rs. ${item['rate'].toStringAsFixed(2)}',
                  'Rs. ${(item['quantity'] * item['rate']).toStringAsFixed(2)}',
                ]).toList(),
              ),

              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                   pw.Text("Grand Total: ", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                   pw.Text("Rs. ${totalAmount.toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16, color: PdfColors.blue900)),
                ]
              ),
              
                pw.SizedBox(height: 10),
                pw.Text(
                  "Amount in Words: Rupees ${_numberToWords(totalAmount.round())} Only",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontStyle: pw.FontStyle.italic),
                ),

               pw.Spacer(),

              // Bank Details from Profile
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text("Bank Details:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 5),
                    pw.Text("Account Name: ${companyProfile.accountName.isNotEmpty ? companyProfile.accountName : companyProfile.companyName}"),
                    pw.Text("Bank: ${companyProfile.bankName}"),
                    pw.Text("Account No: ${companyProfile.accountNumber}"),
                    pw.Text("IFSC: ${companyProfile.ifsc}"),
                    pw.Text("Branch: ${companyProfile.branch}"),
                  ]
                )
              ),
              
              pw.SizedBox(height: 40),

              // Signature Block
              pw.Row(
                 mainAxisAlignment: pw.MainAxisAlignment.end,
                 children: [
                   pw.Column(
                     crossAxisAlignment: pw.CrossAxisAlignment.center, // Center text within the block
                     children: [
                       pw.Text("For ${companyProfile.companyName}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                       pw.SizedBox(height: 40),
                       pw.Text("PROPRIETOR ${companyProfile.proprietorName}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                     ]
                   ),
                 ],
               ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save(), name: 'Invoice_${DateFormat('ddMMyy').format(date)}.pdf');
  }

  // Wrapper for ProjectModel based Material Supply Invoice
  static Future<void> generateProjectSupplyInvoice(ProjectModel project) async {
      final details = project.materialSupplyDetails;
      if (details == null) return;
      
      final profile = await StorageService.loadCompanyProfile();
      
      // Convert BOQItems to map for the generic generator or just reuse logic
      // Let's reuse the logic by mapping
      final items = details.supplyItems.map((e) => {
        'description': e.description,
        'quantity': e.quantity,
        'rate': e.rate,
      }).toList();

      await generateMaterialSupplyInvoice(
        toAddress: "${project.clientName}\n${details.deliveryLocation ?? ''}",
        date: DateTime.now(),
        items: items,
        companyProfile: profile,
      );
  }

  // New Report Generation Methods
  static Future<void> generateProjectsReport(List<ProjectModel> projects) async {
    final pdf = pw.Document();
    final logo = await _loadLogo();
    

    final docNumber = await _generateDocumentNumber('ER/REP/PRO');
    final profile = await StorageService.loadCompanyProfile();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildAdvancedHeader(context, logo, "PROJECTS REPORT", docNumber, profile),
              pw.Center(child: pw.Text("Generated: ${DateFormat('dd-MM-yyyy HH:mm').format(DateTime.now())}")),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                context: context,
                headers: ['Project', 'Type', 'Client', 'Amount', 'Status'],
                data: projects.map((p) => [
                  p.name,
                  p.type.toString().split('.').last,
                  p.clientName,
                  'Rs. ${p.estimatedAmount.toStringAsFixed(0)}',
                  p.status.toString().split('.').last,
                ]).toList(),
              ),
              pw.SizedBox(height: 20),
              pw.Text("Total Projects: ${projects.length}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 30),
              _buildFooter(context),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> generateTransactionsReport(List transactions, DateTime? startDate, DateTime? endDate) async {
    final pdf = pw.Document();
    final logo = await _loadLogo();
    
    var filteredTransactions = transactions;
    if (startDate != null && endDate != null) {
      filteredTransactions = transactions.where((t) {
        return t.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
               t.date.isBefore(endDate.add(const Duration(days: 1)));
      }).toList();
    }

    final totalIncome = filteredTransactions.where((t) => t.type.toString().contains('income')).fold(0.0, (sum, t) => sum + t.amount);
    final totalExpense = filteredTransactions.where((t) => t.type.toString().contains('expense')).fold(0.0, (sum, t) => sum + t.amount);
    
    final docNumber = await _generateDocumentNumber('ER/REP/TRA');
    final profile = await StorageService.loadCompanyProfile();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildAdvancedHeader(context, logo, "TRANSACTIONS REPORT", docNumber, profile),
              pw.Center(child: pw.Text("Period: ${startDate != null ? DateFormat('dd-MM-yyyy').format(startDate) : 'All Time'} to ${endDate != null ? DateFormat('dd-MM-yyyy').format(endDate) : 'Present'}")),
              pw.SizedBox(height: 20),
              pw.Table.fromTextArray(
                context: context,
                headers: ['Date', 'Type', 'Mode', 'Description', 'Amount'],
                data: filteredTransactions.map((t) => [
                  DateFormat('dd-MM-yyyy').format(t.date),
                  t.type.toString().split('.').last.toUpperCase(),
                  t.paymentMode.toString().split('.').last.toUpperCase(),
                  t.description,
                  'Rs. ${t.amount.toStringAsFixed(2)}',
                ]).toList(),
              ),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Total Income:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text("Rs. ${totalIncome.toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.green)),
                ],
              ),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Total Expense:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text("Rs. ${totalExpense.toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.red)),
                ],
              ),
              pw.SizedBox(height: 10),
              pw.Divider(borderStyle: pw.BorderStyle.dotted),
              pw.Row(children: [pw.Text("Payment Mode Summary", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))]),
              pw.SizedBox(height: 5),
              ...['cash', 'online', 'cheque', 'other'].map((mode) {
                final modeTotal = filteredTransactions.where((t) => t.paymentMode.toString().split('.').last == mode).fold(0.0, (sum, t) => sum + t.amount);
                if (modeTotal == 0) return pw.Container();
                return pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(mode.toUpperCase()),
                    pw.Text("Rs. ${modeTotal.toStringAsFixed(2)}"),
                  ],
                );
              }),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Balance:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                  pw.Text("Rs. ${(totalIncome - totalExpense).toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                ],
              ),
              pw.SizedBox(height: 30),
              _buildFooter(context),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> generateDashboardReport(dynamic projectProvider, dynamic transactionProvider) async {
    final pdf = pw.Document();
    final logo = await _loadLogo();
    
    final ongoingCount = projectProvider.ongoingProjects.length;
    final completedCount = projectProvider.completedProjects.length;
    final totalIncome = transactionProvider.totalIncome;
    final totalExpense = transactionProvider.totalExpense;
    
    final docNumber = await _generateDocumentNumber('ER/REP/DASH');
    final profile = await StorageService.loadCompanyProfile();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildAdvancedHeader(context, logo, "DASHBOARD SUMMARY", docNumber, profile),
              pw.Center(child: pw.Text("Generated: ${DateFormat('dd-MM-yyyy HH:mm').format(DateTime.now())}")),
              pw.SizedBox(height: 30),
              
              pw.Text("PROJECT SUMMARY", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  pw.Column(children: [
                    pw.Text("$ongoingCount", style: pw.TextStyle(fontSize: 32, fontWeight: pw.FontWeight.bold, color: PdfColors.blue)),
                    pw.Text("Ongoing Projects"),
                  ]),
                  pw.Column(children: [
                    pw.Text("$completedCount", style: pw.TextStyle(fontSize: 32, fontWeight: pw.FontWeight.bold, color: PdfColors.green)),
                    pw.Text("Completed Projects"),
                  ]),
                ],
              ),
              
              pw.SizedBox(height: 30),
              pw.Divider(),
              pw.SizedBox(height: 20),
              
              pw.Text("FINANCIAL SUMMARY", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18)),
              pw.SizedBox(height: 10),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Total Income:", style: pw.TextStyle(fontSize: 14)),
                  pw.Text("Rs. ${totalIncome.toStringAsFixed(2)}", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.green)),
                ],
              ),
              pw.SizedBox(height: 5),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Total Expense:", style: pw.TextStyle(fontSize: 14)),
                  pw.Text("Rs. ${totalExpense.toStringAsFixed(2)}", style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.red)),
                ],
              ),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Net Balance:", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                  pw.Text("Rs. ${(totalIncome - totalExpense).toStringAsFixed(2)}", style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.SizedBox(height: 30),
              _buildFooter(context),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> generateBOQAnalysisReport(BOQAnalysis analysis, {String docType = 'ER/REP/BOQ'}) async {
    final pdf = pw.Document();
    
    final logo = await _loadLogo();
    
    final currencyFormat = NumberFormat.currency(symbol: 'Rs. ', locale: 'en_IN', decimalDigits: 2);
    final docNumber = await _generateDocumentNumber(docType);
    final profile = await StorageService.loadCompanyProfile();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            _buildAdvancedHeader(context, logo, "BOQ ANALYSIS REPORT", docNumber, profile),
            pw.SizedBox(height: 5),
            pw.Text("Work Name: ${analysis.workName}", style: pw.TextStyle(fontSize: 18)),
            pw.Text("Generated: ${DateFormat('dd-MM-yyyy HH:mm').format(DateTime.now())}", style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
            pw.SizedBox(height: 20),

            // Original BOQ Section
            if (analysis.totalBOQValue > 0) ...[
              pw.Text("Maximum Estimate Amount (Client Limit)", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
              pw.SizedBox(height: 10),
              pw.Table.fromTextArray(
                context: context,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blue700),
                headers: ['Description', 'Qty', 'Unit', 'Rate', 'Total'],
                data: analysis.items
                    .where((i) => i.category == 'Original BOQ')
                    .map((item) => [
                          item.description,
                          item.quantity.toString(),
                          item.unit,
                          currencyFormat.format(item.rate),
                          currencyFormat.format(item.totalCost),
                        ])
                    .toList(),
              ),
              pw.SizedBox(height: 5),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  "Max Estimate Amount: ${currencyFormat.format(analysis.totalBOQValue)}",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14, color: PdfColors.blue900),
                ),
              ),
              pw.SizedBox(height: 20),
            ],

            // Work Execution Section
            pw.Text("1. Work Execution Costs", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
            pw.SizedBox(height: 5),
             ...['Material', 'Labor', 'Transportation', 'Equipment', 'Other'].map((category) {
              final items = analysis.items.where((i) => i.category == category).toList();
              if (items.isEmpty) return pw.Container();

              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(category, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12, color: PdfColors.grey700)),
                  pw.Table.fromTextArray(
                    context: context,
                    border: null,
                    headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                    data: items.map((item) => [
                      item.description,
                      '${item.quantity} ${item.unit} x ${currencyFormat.format(item.rate)}',
                      currencyFormat.format(item.totalCost),
                    ]).toList(),
                  ),
                  pw.SizedBox(height: 5),
                ],
              );
            }).toList(),
            
            pw.SizedBox(height: 15),

            // Material Supply Section
            if (analysis.items.any((i) => i.category == 'Material Supply')) ...[
               pw.Text("2. Material Supply Costs", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
               pw.SizedBox(height: 5),
               ...['Material Supply'].map((category) {
                  final items = analysis.items.where((i) => i.category == category).toList();
                  if (items.isEmpty) return pw.Container();
                  return pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Table.fromTextArray(
                        context: context,
                        border: null,
                        headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                        data: items.map((item) => [
                          item.description,
                          '${item.quantity} ${item.unit} x ${currencyFormat.format(item.rate)}',
                          currencyFormat.format(item.totalCost),
                        ]).toList(),
                      ),
                    ],
                  );
               }),
            ],

            pw.SizedBox(height: 10),
            
            // Financial Summary Page/Section
            pw.Container(
              decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400), borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4))),
              padding: const pw.EdgeInsets.all(10),
              child: pw.Column(
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Total Direct Costs"),
                      pw.Text(currencyFormat.format(analysis.totalDirectCosts)),
                    ],
                  ),
                  pw.SizedBox(height: 5),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Additional Expenses (${analysis.additionalExpensesPercent}%)"),
                      pw.Text(currencyFormat.format(analysis.additionalExpensesAmount)),
                    ],
                  ),
                  pw.Divider(),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Work Execution Subtotal"),
                      pw.Text(currencyFormat.format(analysis.categorizedExpenses['Material']! + analysis.categorizedExpenses['Labor']! + analysis.categorizedExpenses['Equipment']! + analysis.categorizedExpenses['Transportation']! + analysis.categorizedExpenses['Other']!)),
                    ],
                  ),
                  pw.SizedBox(height: 5),
                   pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Material Supply Subtotal"),
                      pw.Text(currencyFormat.format(analysis.categorizedExpenses['Material Supply']!)),
                    ],
                  ),
                  pw.Divider(),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Total Direct Costs", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text(currencyFormat.format(analysis.totalDirectCosts), style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    ], // Added Bold
                  ),
                ],
              ),
            ),
            
            pw.SizedBox(height: 20),

            // Profit Summary
            pw.Container(
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                border: pw.Border.all(color: PdfColors.green700),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
              ),
              padding: const pw.EdgeInsets.all(15),
              child: pw.Column(
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Total BOQ Value (Revenue)", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                      pw.Text(currencyFormat.format(analysis.totalBOQValue), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                    ],
                  ),
                  pw.SizedBox(height: 10),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("Total Estimated Cost", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.red900)),
                      pw.Text(currencyFormat.format(analysis.totalWithAdditional), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.red900)),
                    ],
                  ),
                  pw.Divider(color: PdfColors.grey),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("PROJECTED PROFIT", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                      pw.Text(
                        currencyFormat.format(analysis.projectedProfit),
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 16,
                          color: analysis.projectedProfit >= 0 ? PdfColors.green900 : PdfColors.red900,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 5),
                  pw.Align(
                    alignment: pw.Alignment.centerRight,
                    child: pw.Text(
                      "Margin: ${analysis.projectedProfitMargin.toStringAsFixed(2)}%",
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: analysis.projectedProfitMargin >= 0 ? PdfColors.green900 : PdfColors.red900),
                    ),
                  ),

                  if (analysis.totalBOQValue > 0) ...[
                    pw.Divider(color: PdfColors.grey),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text("MINIMUM SELLING PRICE", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                        pw.Text(
                          currencyFormat.format(analysis.minimumSellingPrice),
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14, color: PdfColors.blue900),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 10),
                     pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text("MAX DISCOUNT POSSIBLE", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                        pw.Text(
                          currencyFormat.format(analysis.maxPossibleDiscount),
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14, color: PdfColors.green900),
                        ),
                      ],
                    ),
                     pw.Align(
                      alignment: pw.Alignment.centerRight,
                      child: pw.Text(
                        "${analysis.maxDiscountPercent.toStringAsFixed(1)}% discount from Max Estimate",
                        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                      ),
                    ),
                  ]
                ],
              ),
            ),
             pw.SizedBox(height: 20),
             pw.Text("Note: This is an estimated analysis generated by ELECTRICALROOT ERP.", style: const pw.TextStyle(color: PdfColors.grey600, fontSize: 10)),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'BOQ_Analysis_${analysis.workName}.pdf',
    );
  }

  // Generate BOQ Estimate PDF (Feasibility Analysis)
  static Future<String> generateBOQEstimatePDF(BOQAnalysis estimate) async {
    // Use the same BOQ analysis report generator
    await generateBOQAnalysisReport(estimate);
    return 'BOQ_Estimate_${estimate.workName}.pdf';
  }

  static pw.Widget _buildFooter(pw.Context context) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text("For ELECTRICALROOT", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 40),
          pw.Text("PROPRIETOR : SYAMLAL T S", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  static Future<void> generateSectionReport(List<ProjectModel> projects, String? sectionName) async {
    final pdf = pw.Document();
    
    final logo = await _loadLogo();
    
    // Identify sections to report on
    List<String> sectionsToReport = [];
    if (sectionName != null && sectionName.isNotEmpty) {
      sectionsToReport = [sectionName];
    } else {
      // All sections (unique client names)
      sectionsToReport = projects.map((p) => p.clientName).where((n) => n.isNotEmpty).toSet().toList()..sort();
    }

    if (sectionsToReport.isEmpty) return;

    final docNumber = await _generateDocumentNumber('ER/REP/S.WS');
    final profile = await StorageService.loadCompanyProfile();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
             _buildAdvancedHeader(context, logo, sectionName != null && sectionName.isNotEmpty ? "SECTION-WISE REPORT: $sectionName" : "ALL SECTIONS REPORT", docNumber, profile),
             
             ...sectionsToReport.map((section) {
               final filteredProjects = projects.where((p) => p.clientName.toLowerCase() == section.toLowerCase()).toList();
               if (filteredProjects.isEmpty) return pw.Container();
               
               final sectionTotal = filteredProjects.fold(0.0, (sum, p) => sum + p.estimatedAmount);

               return pw.Column(
                 crossAxisAlignment: pw.CrossAxisAlignment.start,
                 children: [
                   pw.SizedBox(height: 20),
                   pw.Container(
                     width: double.infinity,
                     padding: const pw.EdgeInsets.all(5),
                     color: PdfColors.grey200,
                     child: pw.Text("SECTION: $section", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                   ),
                   pw.SizedBox(height: 10),
                   pw.Table.fromTextArray(
                     context: context,
                     headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 10),
                     headerDecoration: const pw.BoxDecoration(color: PdfColors.blue700),
                     headers: ['Project', 'Work Code', 'Amount', 'Status', 'Mode'],
                     data: filteredProjects.map((p) => [
                       p.name,
                       p.ksebDetails?.workCode ?? '-',
                       'Rs. ${p.estimatedAmount.toStringAsFixed(0)}',
                       p.status.name.toUpperCase(),
                       (p.ksebDetails?.isSubContracted == true) ? "Sub-Contract" : "Direct",
                     ]).toList(),
                   ),
                   pw.SizedBox(height: 5),
                   pw.Align(
                     alignment: pw.Alignment.centerRight,
                     child: pw.Text("Section Total: Rs. ${sectionTotal.toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                   ),
                   pw.Divider(),
                 ]
               );
             }),
             
             pw.SizedBox(height: 30),
             _buildFooter(context),
          ];
        }
      )
    );
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> generatePeriodAbstractReport(List<ProjectModel> projects, DateTime? startDate, DateTime? endDate) async {
    final pdf = pw.Document();
    
    final logo = await _loadLogo();
    
    // Filter logic: Projects created (startDate) within range? Or completed?
    // User asked for "This month/year abstract". Usually means active or started.
    // Let's use startDate.
    var filteredProjects = projects;
    String periodLabel = "All Time";

    if (startDate != null && endDate != null) {
      filteredProjects = projects.where((p) {
        return p.startDate.isAfter(startDate.subtract(const Duration(days: 1))) &&
               p.startDate.isBefore(endDate.add(const Duration(days: 1)));
      }).toList();
      periodLabel = "${DateFormat('dd-MM-yyyy').format(startDate)} to ${DateFormat('dd-MM-yyyy').format(endDate)}";
    }

    // Totals
    final totalAmount = filteredProjects.fold(0.0, (sum, p) => sum + p.estimatedAmount);
    
    // Quick Stats
    final subContractProjects = filteredProjects.where((p) => p.ksebDetails?.isSubContracted == true).toList();
    final directProjects = filteredProjects.where((p) => p.ksebDetails?.isSubContracted != true).toList();
    
    final subContractTotal = subContractProjects.fold(0.0, (sum, p) => sum + p.estimatedAmount);
    final directTotal = directProjects.fold(0.0, (sum, p) => sum + p.estimatedAmount);

    final docNumber = await _generateDocumentNumber('ER/REP/PA');
    final profile = await StorageService.loadCompanyProfile();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
             _buildAdvancedHeader(context, logo, "PERIOD ABSTRACT REPORT", docNumber, profile),
             pw.Text("Period: $periodLabel"),
             pw.SizedBox(height: 20),
             
             if (filteredProjects.isEmpty)
               pw.Text("No projects found for this period.")
             else
               pw.Table.fromTextArray(
                 context: context,
                 headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                 headerDecoration: const pw.BoxDecoration(color: PdfColors.blue700),
                 headers: ['Date', 'Project', 'Client/Section', 'Amount', 'Mode'],
                 data: filteredProjects.map((p) => [
                   DateFormat('dd-MM-yy').format(p.startDate),
                   p.name,
                   p.clientName,
                   'Rs. ${p.estimatedAmount.toStringAsFixed(0)}',
                   (p.ksebDetails?.isSubContracted == true) ? "Sub-Contract" : "Direct",
                 ]).toList(),
               ),
             
             pw.SizedBox(height: 20),
             pw.Divider(),
             pw.Row(
               mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
               children: [
                 pw.Text("Total Estimated Value:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                 pw.Text("Rs. ${totalAmount.toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
               ]
             ),
             
             pw.SizedBox(height: 30),
             pw.Text("EXECUTION SUMMARY", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
             pw.SizedBox(height: 10),
             pw.Table.fromTextArray(
               context: context,
               headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.grey200),
               headers: ['Type', 'Count', 'Total Value'],
               data: [
                 ['Direct Execution (Labor)', '${directProjects.length}', 'Rs. ${directTotal.toStringAsFixed(2)}'],
                 ['Sub-Contracted', '${subContractProjects.length}', 'Rs. ${subContractTotal.toStringAsFixed(2)}'],
               ]
             )
          ];
        }
      )
    );
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> generateDetailedProjectReport(ProjectModel project) async {
    final pdf = pw.Document();
    final logo = await _loadLogo();
    
    final kseb = project.ksebDetails;
    
    final docNumber = await _generateDocumentNumber('ER/REP/DPR');
    final profile = await StorageService.loadCompanyProfile();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            _buildAdvancedHeader(context, logo, "DETAILED PROJECT REPORT", docNumber, profile),
            pw.SizedBox(height: 10),
            
            // Basic Info
            pw.Container(
              decoration: pw.BoxDecoration(border: pw.Border.all(), borderRadius: pw.BorderRadius.circular(4)),
              padding: const pw.EdgeInsets.all(10),
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                 pw.Text("Project: ${project.name}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                 pw.Text("Client/Section: ${project.clientName}"),
                 pw.Text("Status: ${project.status.name.toUpperCase()}"),
                 pw.Text("Estimated Amount: Rs. ${project.estimatedAmount.toStringAsFixed(2)}"),
                 if(project.type == ProjectType.ksebContract) ...[
                   pw.Text("Unique ID: ${kseb?.uniqueId ?? '-'}"),
                   pw.Text("Work Code: ${kseb?.workCode ?? '-'}"),
                 ]
              ])
            ),
            pw.SizedBox(height: 20),

            // Execution Mode
            pw.Text("EXECUTION MODE", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            if (kseb?.isSubContracted == true) 
               pw.Text("Sub-Contracted To: ${kseb?.subContractorName ?? 'Unknown'} (Amt: Rs. ${kseb?.subContractAmount ?? 0})")
            else 
               pw.Text("Direct Execution (Labor & Material)"),
            
            pw.SizedBox(height: 20),
            
            // Contract info
            if (kseb != null) ...[
              pw.Text("CONTRACT DETAILS", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Bullet(text: "Agreement No: ${kseb.agreementNumber ?? 'N/A'} (Date: ${kseb.agreementDate != null ? DateFormat('dd-MM-yyyy').format(kseb.agreementDate!) : '-'})"),
              pw.Bullet(text: "Work Order No: ${kseb.workOrderNumber ?? 'N/A'}"),
              pw.Bullet(text: "Completion Date: ${kseb.completionDate != null ? DateFormat('dd-MM-yyyy').format(kseb.completionDate!) : '-'}"),
              if (kseb.timeExtensions.isNotEmpty) ...[
                 pw.SizedBox(height: 5),
                 pw.Text("Time Extensions:", style: pw.TextStyle(fontStyle: pw.FontStyle.italic)),
                 ...kseb.timeExtensions.map((e) => pw.Bullet(text: "Order ${e.orderNumber} -> ${DateFormat('dd-MM-yyyy').format(e.extendedDate)}"))
              ]
            ],
            
            pw.SizedBox(height: 20),
            
            // Field Details Summary
            if (project.fieldDetails != null) ...[
               pw.Text("FIELD WORK (POLEVAR)", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
               pw.Text("Summary: ${project.fieldDetails?.summary ?? '-'}"),
               if ((project.fieldDetails?.poles.length ?? 0) > 0)
                  pw.Text("Total Items: ${project.fieldDetails!.poles.length} (See separate Field Details PDF for full list)")
            ],
            pw.SizedBox(height: 30),
            _buildFooter(context),
          ];
        }
      )
    ); 
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> generateFieldDetailsReport(ProjectModel project) async {
    final pdf = pw.Document();
    
    final logo = await _loadLogo();
    
    // Safety: Extract all data to local variables
    final details = project.fieldDetails;
    if (details == null) {
      throw Exception("Polevar details are missing. Please Save first.");
    }

    final String safeProjectName = project.name.isNotEmpty ? project.name : "Unknown Project";
    final String safeDate = DateFormat('dd-MM-yyyy').format(DateTime.now());
    final String safeSummary = details.summary.isNotEmpty ? (details.summary) : "No summary provided.";
    final docNumber = await _generateDocumentNumber('ER/PRO/P.VAR');
    final profile = await StorageService.loadCompanyProfile();

     pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildAdvancedHeader(context, logo, "FIELD WORK DETAILS (POLEVAR)", docNumber, profile),
              pw.Text("Project: $safeProjectName"),
              pw.Text("Date: $safeDate"),
              pw.SizedBox(height: 20),
              pw.Divider(),
              pw.SizedBox(height: 10),
              
              pw.Text("SUMMARY:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(safeSummary),
              pw.SizedBox(height: 20),

              pw.Text("DETAILS:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              
              if (details.poles.isEmpty)
                pw.Text("No items recorded.")
              else 
                pw.Table.fromTextArray(
                  context: context,
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
                  headers: ['SL NO', 'LOCATION', 'WORK DETAILS'],
                  columnWidths: {
                    0: const pw.FixedColumnWidth(50), 
                    1: const pw.FlexColumnWidth(1),
                    2: const pw.FlexColumnWidth(2),
                  },
                  data: details.poles.map((p) => [
                    p.poleNumber.toString(),
                    p.location.toString(),
                    p.description.toString(),
                  ]).toList(),
                ),

              pw.Spacer(),
              pw.Divider(),
              pw.Text("ELECTRICALROOT Generated Report"),
              pw.SizedBox(height: 20),
              _buildFooter(context),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Field_Details_Report.pdf',
    );
  }

  static Future<void> generateAssetsReport(List<AssetModel> assets) async {
    final pdf = pw.Document();
    
    final logo = await _loadLogo();

    final docNumber = await _generateDocumentNumber('ER/REP/ASSE');
    final totalValue = assets.fold(0.0, (sum, a) => sum + a.currentValue);
    final profile = await StorageService.loadCompanyProfile();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
             _buildAdvancedHeader(context, logo, "COMPANY ASSETS REPORT", docNumber, profile),
             pw.SizedBox(height: 10),
             pw.Center(child: pw.Text("Generated: ${DateFormat('dd-MM-yyyy HH:mm').format(DateTime.now())}")),
             pw.SizedBox(height: 20),
             
             if (assets.isEmpty)
               pw.Text("No assets recorded.")
             else
               pw.Table.fromTextArray(
                 context: context,
                 headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                 headerDecoration: const pw.BoxDecoration(color: PdfColors.blue700),
                 headers: ['Asset Name', 'Type', 'Description', 'Purchased', 'Orig. Value', 'Cur. Value'],
                 data: assets.map((a) => [
                   a.name,
                   a.type.toString().split('.').last.toUpperCase(),
                   a.description,
                   DateFormat('dd-MM-yy').format(a.purchaseDate),
                   'Rs. ${a.purchaseValue.toStringAsFixed(0)}',
                   'Rs. ${a.currentValue.toStringAsFixed(0)}',
                 ]).toList(),
               ),
             
             pw.SizedBox(height: 20),
             pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text("Total Asset Value: Rs. ${totalValue.toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16))),
             pw.SizedBox(height: 30),
             _buildFooter(context),
          ];
        }
      )
    );
     await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Assets_Report.pdf',
    );
  }

  static Future<void> generateBalanceSheet(dynamic assetProvider, dynamic transactionProvider) async {
    final pdf = pw.Document();
    
    final logo = await _loadLogo();
    
    // Financial Data
    final double totalAssetsValue = assetProvider.totalAssetValue;
    final double totalCashIncome = transactionProvider.totalIncome;
    final double totalCashExpense = transactionProvider.totalExpense;
    final double cashBalance = totalCashIncome - totalCashExpense;
    
    // For a simple Balance Sheet:
    // Assets = Fixed Assets (Equipment etc) + Current Assets (Cash Balance)
    // Liabilities = (Not tracking loans yet) -> 0
    // Equity = Assets - Liabilities
    
    final docNumber = await _generateDocumentNumber('ER/REP/BAL.S');
    final totalEquity = totalAssetsValue + cashBalance;
    final profile = await StorageService.loadCompanyProfile();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildAdvancedHeader(context, logo, "BALANCE SHEET", docNumber, profile),
              pw.Center(child: pw.Text("As on ${DateFormat('dd-MM-yyyy').format(DateTime.now())}")),
              pw.SizedBox(height: 30),
              
              pw.Text("ASSETS", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18, color: PdfColors.blue900)),
              pw.SizedBox(height: 10),
              
              // Fixed Assets
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
                child: pw.Column(
                  children: [
                    pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text("Fixed Assets (Tools, Vehicles, Equipment)", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text("Rs. ${totalAssetsValue.toStringAsFixed(2)}"),
                    ]),
                  ]
                )
              ),
              
              // Current Assets
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: const pw.BoxDecoration(border: pw.Border(left: pw.BorderSide(color: PdfColors.grey300), right: pw.BorderSide(color: PdfColors.grey300), bottom: pw.BorderSide(color: PdfColors.grey300))),
                child: pw.Column(
                  children: [
                     pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text("Current Assets (Cash in Hand/Bank)", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text("Rs. ${cashBalance.toStringAsFixed(2)}"),
                    ]),
                  ]
                )
              ),
              
              pw.SizedBox(height: 10),
              pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                 pw.Text("TOTAL ASSETS", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                 pw.Text("Rs. ${totalEquity.toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16, color: PdfColors.green900)),
              ]),

              pw.SizedBox(height: 40),
              
              pw.Text("LIABILITY & EQUITY", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18, color: PdfColors.blue900)),
               pw.SizedBox(height: 10),
               
               pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
                child: pw.Column(
                  children: [
                    pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                      pw.Text("Owner's Equity / Net Worth", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text("Rs. ${totalEquity.toStringAsFixed(2)}"),
                    ]),
                  ]
                )
              ),
               pw.SizedBox(height: 10),
               pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                 pw.Text("TOTAL LIABILITY & EQUITY", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                 pw.Text("Rs. ${totalEquity.toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16, color: PdfColors.green900)),
              ]),
              
              pw.SizedBox(height: 40),
              _buildFooter(context),
            ],
          );
        },
      ),
    );
     await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Balance_Sheet.pdf',
    );
  }

  static Future<void> generateIncomeTaxReport(dynamic transactionProvider, DateTime? startDate, DateTime? endDate) async {
    final pdf = pw.Document();
    
    final logo = await _loadLogo();
    
    // Filter Transactions
    List<dynamic> transactions = transactionProvider.transactions;
    String periodLabel = "All Time";

    if (startDate != null && endDate != null) {
      transactions = transactions.where((t) {
        return t.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
               t.date.isBefore(endDate.add(const Duration(days: 1)));
      }).toList();
      periodLabel = "${DateFormat('dd-MM-yyyy').format(startDate)} to ${DateFormat('dd-MM-yyyy').format(endDate)}";
    }

    final incomeTransactions = transactions.where((t) => t.type == TransactionType.income).toList();
    final expenseTransactions = transactions.where((t) => t.type == TransactionType.expense).toList();

    final totalIncome = incomeTransactions.fold(0.0, (sum, t) => sum + t.amount);
    final totalExpense = expenseTransactions.fold(0.0, (sum, t) => sum + t.amount);
    final docNumber = await _generateDocumentNumber('ER/REP/IN.TAX');
    final netProfit = totalIncome - totalExpense;
    final profile = await StorageService.loadCompanyProfile();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
             _buildAdvancedHeader(context, logo, "INCOME TAX COMPUTATION SHEET", docNumber, profile),
             pw.Center(child: pw.Text("Period: $periodLabel")),
             pw.SizedBox(height: 20),
             
             // Section A: Income
             pw.Container(
               color: PdfColors.grey200,
               padding: const pw.EdgeInsets.all(5),
               width: double.infinity,
               child: pw.Text("A. GROSS RECEIPTS / INCOME", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
             ),
             pw.Table.fromTextArray(
               context: context,
               headers: ['Date', 'Description', 'Amount'],
               data: incomeTransactions.map((t) => [
                 DateFormat('dd-MM-yy').format(t.date),
                 t.description,
                 t.amount.toStringAsFixed(2)
               ]).toList(),
             ),
             pw.Align(
               alignment: pw.Alignment.centerRight,
               child: pw.Padding(
                 padding: const pw.EdgeInsets.only(top: 5),
                 child: pw.Text("Total Gross Receipts: Rs. ${totalIncome.toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))
               )
             ),
             
             pw.SizedBox(height: 20),
             
             // Section B: Expenses
             pw.Container(
               color: PdfColors.grey200,
               padding: const pw.EdgeInsets.all(5),
               width: double.infinity,
               child: pw.Text("B. DEDUCTIBLE EXPENSES", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
             ),
             pw.Table.fromTextArray(
               context: context,
               headers: ['Date', 'Description', 'Amount'],
               data: expenseTransactions.map((t) => [
                 DateFormat('dd-MM-yy').format(t.date),
                 t.description,
                 t.amount.toStringAsFixed(2)
               ]).toList(),
             ),
             pw.Align(
               alignment: pw.Alignment.centerRight,
               child: pw.Padding(
                 padding: const pw.EdgeInsets.only(top: 5),
                 child: pw.Text("Total Deductions: Rs. ${totalExpense.toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))
               )
             ),
             
             pw.SizedBox(height: 30),
             
             // Profit Summary
             pw.Container(
               decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.black)),
               padding: const pw.EdgeInsets.all(10),
               child: pw.Column(
                 children: [
                   pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                     pw.Text("Total Gross Income (A)", style: pw.TextStyle(fontSize: 14)),
                     pw.Text("Rs. ${totalIncome.toStringAsFixed(2)}", style: pw.TextStyle(fontSize: 14)),
                   ]),
                   pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                     pw.Text("Less: Total Expenses (B)", style: pw.TextStyle(fontSize: 14)),
                     pw.Text("Rs. ${totalExpense.toStringAsFixed(2)}", style: pw.TextStyle(fontSize: 14)),
                   ]),
                   pw.Divider(),
                   pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                     pw.Text("NET TAXABLE INCOME", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
                     pw.Text("Rs. ${netProfit.toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16, color: netProfit >= 0 ? PdfColors.green900 : PdfColors.red900)),
                   ]),
                 ]
               )
             ),
             
             pw.SizedBox(height: 20),
             pw.Text("Note: This statement is computer generated for the purpose of Income Tax filing estimation.", style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 10)),
             
             pw.SizedBox(height: 30),
             _buildFooter(context),
          ];
        }
      )
    );
     await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Income_Tax_Sheet.pdf',
    );
  }
  static Future<void> generateSelfDeclaration(ProjectModel project) async {
    final pdf = pw.Document();
    
    final logo = await _loadLogo();
    
    final docNumber = await _generateDocumentNumber('ER/PRO/SELF.D');
    final declarationText = project.selfDeclaration ?? 
        "I, SYAMLAL T S, hereby declare that the work '${project.name}' for ${project.clientName} has been completed successfully as per the requirements. All safety protocols and standards were adhered to during the execution of this project.";
    final profile = await StorageService.loadCompanyProfile();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildAdvancedHeader(context, logo, "SELF DECLARATION", docNumber, profile),
              pw.SizedBox(height: 20),
              pw.Text("Project Name: ${project.name}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
              pw.Text("Client/Section: ${project.clientName}", style: const pw.TextStyle(fontSize: 12)),
              if (project.ksebDetails?.workCode != null)
                pw.Text("Work Code: ${project.ksebDetails!.workCode}", style: const pw.TextStyle(fontSize: 12)),
              
              pw.SizedBox(height: 30),
              
              pw.Text("DECLARATION", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16, decoration: pw.TextDecoration.underline)),
              pw.SizedBox(height: 20),
              
              pw.Paragraph(
                text: declarationText,
                style: const pw.TextStyle(fontSize: 12, lineSpacing: 5),
              ),
              
              pw.SizedBox(height: 50),
              
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                   pw.Column(
                     crossAxisAlignment: pw.CrossAxisAlignment.start,
                     children: [
                       pw.Text("Date: ${DateFormat('dd-MM-yyyy').format(DateTime.now())}"),
                       pw.Text("Place: Thrissur"),
                     ],
                   ),
                   _buildFooter(context),
                ],
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Self_Declaration_${project.name}.pdf',
    );
  }

  static Future<void> generatePaymentVoucher(ProjectModel project, String payeeName, double amount, String purpose, DateTime date) async {
    final pdf = pw.Document();
    
    final logo = await _loadLogo();

    final docNumber = await _generateDocumentNumber('ER/PRO/PV');
    final currencyFormat = NumberFormat.currency(symbol: 'Rs. ', locale: 'en_IN', decimalDigits: 2);
    final profile = await StorageService.loadCompanyProfile();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildAdvancedHeader(context, logo, "PAYMENT VOUCHER", docNumber, profile),
              pw.SizedBox(height: 20),
              
              pw.Container(
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(border: pw.Border.all(), borderRadius: pw.BorderRadius.circular(4)),
                child: pw.Column(children: [
                   pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                     pw.Text("Paid To:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                     pw.Text(payeeName, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
                   ]),
                   pw.SizedBox(height: 5),
                   pw.Divider(borderStyle: pw.BorderStyle.dotted),
                   pw.SizedBox(height: 5),
                   pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                     pw.Text("Project:"),
                     pw.Text(project.name),
                   ]),
                   pw.SizedBox(height: 5),
                   pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                     pw.Text("Date:"),
                     pw.Text(DateFormat('dd-MM-yyyy').format(date)),
                   ]),
                ])
              ),

              pw.SizedBox(height: 20),
              
              pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey300),
                  children: [
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                      children: [
                        pw.Padding(padding: const pw.EdgeInsets.all(10), child: pw.Text("Description")),
                        pw.Padding(padding: const pw.EdgeInsets.all(10), child: pw.Text("Amount")),
                      ]
                    ),
                    pw.TableRow(
                      children: [
                        pw.Padding(padding: const pw.EdgeInsets.all(10), child: pw.Text(purpose)),
                        pw.Padding(padding: const pw.EdgeInsets.all(10), child: pw.Text(currencyFormat.format(amount), style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                      ]
                    ),
                  ]
              ),
              
              pw.SizedBox(height: 10),
              pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text("Total Amount: ${currencyFormat.format(amount)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16))),
              pw.SizedBox(height: 5),
              pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text("(${_numberToWords(amount.toInt())} Only)", style: pw.TextStyle(fontStyle: pw.FontStyle.italic))),

              pw.SizedBox(height: 50),
              
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                   pw.Column(
                     children: [
                       pw.Container(height: 40, width: 120, decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide()))),
                       pw.SizedBox(height: 5),
                       pw.Text("Authorized Signature"),
                     ]
                   ),
                   pw.Column(
                     children: [
                       pw.Container(height: 40, width: 120, decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide()))),
                       pw.SizedBox(height: 5),
                       pw.Text("Receiver's Signature"),
                     ]
                   ),
                ]
              ),
              pw.Spacer(),
              _buildFooter(context),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save(), name: 'Payment_Voucher.pdf');
  }

  static Future<void> generateCompletionRequest(ProjectModel project) async {
    final pdf = pw.Document();
    
    final logo = await _loadLogo();

    final docNumber = await _generateDocumentNumber('ER/PRO/COMPL');
    final profile = await StorageService.loadCompanyProfile();
    
    // Default text, could be passed or stored
    final bodyText = "We are pleased to inform you that the work '${project.name}' (Work Code: ${project.ksebDetails?.workCode ?? 'N/A'}) has been completed satisfactorily. We request you to kindly inspect the site and issue the Completion Certificate at your earliest convenience.";

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildAdvancedHeader(context, logo, "COMPLETION REQUEST", docNumber, profile),
              pw.SizedBox(height: 30),
              
              pw.Text("To,", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text("The Assistant Engineer,"),
              pw.Text("KSEB Electrical Section,"),
              pw.Text("${project.clientName}."),
              
              pw.SizedBox(height: 20),
              pw.Text("Date: ${DateFormat('dd-MM-yyyy').format(DateTime.now())}"),
              pw.SizedBox(height: 20),
              
              pw.Text("Sub: Work Completion Report - Reg.", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, decoration: pw.TextDecoration.underline)),
              pw.SizedBox(height: 20),
              
              pw.Text("Sir/Madam,"),
              pw.SizedBox(height: 10),
              pw.Paragraph(text: bodyText, style: const pw.TextStyle(fontSize: 12, lineSpacing: 5)),
              
              pw.SizedBox(height: 40),
              pw.Text("Work Details:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Bullet(text: "Project: ${project.name}"),
              pw.Bullet(text: "Agreement No: ${project.ksebDetails?.agreementNumber ?? '-'}"),
              pw.Bullet(text: "Work Order No: ${project.ksebDetails?.workOrderNumber ?? '-'}"),
              
              pw.SizedBox(height: 60),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Text("Yours Faithfully,"),
                    pw.SizedBox(height: 30),
                    pw.Text("SYAMLAL T S", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text("Proprietor, ELECTRICALROOT"),
                  ]
                )
              ),
              
              pw.Spacer(),
              _buildFooter(context),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save(), name: 'Completion_Request.pdf');
  }

  // NEW LABOR METHODS

  static Future<String> generateLaborPaymentVoucher(LaborModel labor, Transaction transaction) async {
    final pdf = pw.Document();
    
    final logo = await _loadLogo();
    
    final currencyFormat = NumberFormat.currency(symbol: 'Rs. ', locale: 'en_IN', decimalDigits: 2);
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm a');
    final profile = await StorageService.loadCompanyProfile();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
               _buildHeader(context, logo, "PAYMENT VOUCHER", profile),
               
               pw.SizedBox(height: 10),
               
               pw.Center(
                 child: pw.Text("PAYMENT RECEIPT", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16, decoration: pw.TextDecoration.underline)),
               ),
               
               pw.SizedBox(height: 20),

               pw.Container(
                 padding: const pw.EdgeInsets.all(15),
                 decoration: pw.BoxDecoration(
                   border: pw.Border.all(color: PdfColors.grey400),
                   borderRadius: pw.BorderRadius.circular(4),
                   color: PdfColors.grey100,
                 ),
                 child: pw.Column(
                   children: [
                     pw.Row(
                       mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                       children: [
                         pw.Text("Voucher ID:", style: pw.TextStyle(color: PdfColors.grey700)),
                         pw.Text(transaction.id.substring(transaction.id.length - 6), style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                       ],
                     ),
                     pw.SizedBox(height: 5),
                     pw.Row(
                       mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                       children: [
                         pw.Text("Date:", style: pw.TextStyle(color: PdfColors.grey700)),
                         pw.Text(dateFormat.format(transaction.date), style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                       ],
                     ),
                   ],
                 ),
               ),
               
               pw.SizedBox(height: 20),
               
               pw.Table(
                 border: pw.TableBorder.all(color: PdfColors.grey300),
                 children: [
                   pw.TableRow(
                     decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                     children: [
                       pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Paid To")),
                       pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(labor.name, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14))),
                     ]
                   ),
                   pw.TableRow(
                     children: [
                       pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Payment For")),
                       pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(transaction.description)),
                     ]
                   ),
                   pw.TableRow(
                     children: [
                       pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Category")),
                       pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(transaction.category ?? 'General')),
                     ]
                   ),
                   if (transaction.projectName != null)
                   pw.TableRow(
                     children: [
                       pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Project")),
                       pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(transaction.projectName!)),
                     ]
                   ),
                   pw.TableRow(
                     decoration: const pw.BoxDecoration(color: PdfColors.green50),
                     children: [
                       pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text("Amount Paid", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                       pw.Padding(padding: const pw.EdgeInsets.all(8), child: pw.Text(currencyFormat.format(transaction.amount), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16, color: PdfColors.green900))),
                     ]
                   ),
                 ]
               ),
               
               pw.SizedBox(height: 40),
               
               pw.Row(
                 mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                 children: [
                   pw.Column(
                     children: [
                       pw.Container(height: 30, width: 100, decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide()))),
                       pw.SizedBox(height: 5),
                       pw.Text("Authorized Signature", style: const pw.TextStyle(fontSize: 10)),
                     ],
                   ),
                   pw.Column(
                     children: [
                       pw.Container(height: 30, width: 100, decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide()))),
                       pw.SizedBox(height: 5),
                       pw.Text("Receiver's Signature", style: const pw.TextStyle(fontSize: 10)),
                     ],
                   ),
                 ],
               ),
               
                pw.Spacer(),
               _buildReportFooter(context),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Voucher_${labor.name}_${transaction.date.millisecondsSinceEpoch}.pdf',
    );
    return 'Voucher_Success';
  }

  static Future<String> generateLaborStatement(LaborModel labor, List<LaborAttendanceModel> attendance, List<Transaction> transactions) async {
    final pdf = pw.Document();
    
    final logo = await _loadLogo();
    
    final currencyFormat = NumberFormat.currency(symbol: 'Rs. ', locale: 'en_IN', decimalDigits: 2);
    final dateFormat = DateFormat('dd-MM-yyyy');

    // Filter relevant transactions
    final payments = transactions.where((t) => t.category == 'Labor' || t.category == 'Labor Bonus' || t.category == 'Labor Advance' || t.category == 'Food Allowance' || t.category == 'Accommodation').toList();
    payments.sort((a, b) => b.date.compareTo(a.date)); // Newest first

    // Calculate Financials for the Period
    double totalDays = attendance.fold(0.0, (sum, a) => sum + (a.attendanceValue ?? 0.0));
    double dailyRate = labor.dailyRate;
    double salaryEarned = totalDays * dailyRate;
    
    // Allowances & Bonuses within period
    double foodEarned = totalDays * (labor.foodAllowance ?? 0.0);
    double accEarned = totalDays * (labor.accommodationAllowance ?? 0.0);
    double totalEarnings = salaryEarned + foodEarned + accEarned;

    // Payments Breakdown
    double advancesPaid = payments.where((t) => t.category == 'Labor Advance').fold(0.0, (sum, t) => sum + (t.amount));
    double salaryPaid = payments.where((t) => t.category == 'Labor' || t.category == 'Labor Bonus').fold(0.0, (sum, t) => sum + (t.amount));
    double allowancesPaid = payments.where((t) => t.category == 'Food Allowance' || t.category == 'Accommodation').fold(0.0, (sum, t) => sum + (t.amount));
    
    double totalPaid = advancesPaid + salaryPaid + allowancesPaid;
    double periodBalance = totalEarnings - totalPaid;
    final profile = await StorageService.loadCompanyProfile();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            _buildHeader(context, logo, "LABOR PERIOD STATEMENT", profile),
            
            pw.SizedBox(height: 10),
            
            // Labor Info Block
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              color: PdfColors.grey100,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text("Name: ${labor.name}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                      pw.Text("Category: ${labor.category.name}"),
                      pw.Text("Period: ${attendance.isNotEmpty ? '${dateFormat.format(attendance.last.date)} to ${dateFormat.format(attendance.first.date)}' : 'No Attendance Records'}"),
                    ]
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text("Daily Rate: ${currencyFormat.format(dailyRate)}"),
                      pw.Text("Total Days Worked: ${totalDays.toStringAsFixed(1)}"),
                    ]
                  ),
                ]
              ),
            ),
            
            pw.SizedBox(height: 20),

            // Financial Summary Block
            pw.Text("Period Financial Summary", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
            pw.SizedBox(height: 5),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Earnings Column
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("EARNINGS", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.blue800)),
                        pw.Divider(thickness: 0.5),
                        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text("Salary:"), pw.Text(currencyFormat.format(salaryEarned))]),
                        if (foodEarned > 0) pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text("Food Allow:"), pw.Text(currencyFormat.format(foodEarned))]),
                        if (accEarned > 0) pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text("Acc Allow:"), pw.Text(currencyFormat.format(accEarned))]),
                        pw.Divider(thickness: 0.5),
                        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                          pw.Text("Total Earnings:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), 
                          pw.Text(currencyFormat.format(totalEarnings), style: pw.TextStyle(fontWeight: pw.FontWeight.bold))
                        ]),
                      ]
                    )
                  )
                ),
                pw.SizedBox(width: 10),
                // Payments Column
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey300)),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text("PAYMENTS RECEIVED", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.green800)),
                        pw.Divider(thickness: 0.5),
                        if (advancesPaid > 0) pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text("Advances:"), pw.Text(currencyFormat.format(advancesPaid))]),
                        if (salaryPaid > 0) pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text("Cash/Salary:"), pw.Text(currencyFormat.format(salaryPaid))]),
                        if (allowancesPaid > 0) pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text("Allowances:"), pw.Text(currencyFormat.format(allowancesPaid))]),
                        pw.Divider(thickness: 0.5),
                        pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
                          pw.Text("Total Paid:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)), 
                          pw.Text(currencyFormat.format(totalPaid), style: pw.TextStyle(fontWeight: pw.FontWeight.bold))
                        ]),
                      ]
                    )
                  )
                ),
              ]
            ),
            
            pw.SizedBox(height: 10),
            
            // Period Balance
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              color: periodBalance > 0 ? PdfColors.orange50 : PdfColors.green50,
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("Balance for this Period:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                  pw.Text(
                    currencyFormat.format(periodBalance), 
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14, color: periodBalance > 0 ? PdfColors.orange900 : PdfColors.green900)
                  ),
                ]
              )
            ),
            
            pw.SizedBox(height: 20),
            
            pw.Text("Payment History", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
            pw.SizedBox(height: 5),
            
            pw.Table.fromTextArray(
              context: context,
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blue700),
              headers: ['Date', 'Category', 'Project', 'Amount'],
              data: payments.map((t) => [
                dateFormat.format(t.date),
                t.category ?? 'General',
                t.projectName ?? 'N/A',
                currencyFormat.format(t.amount),
              ]).toList(),
            ),
            
            pw.SizedBox(height: 20),
            
            pw.Text("Attendance Summary (Last 30 Days)", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
            pw.SizedBox(height: 5),
            
            pw.Table.fromTextArray(
              context: context,
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
              headers: ['Date', 'Status', 'Project'],
              data: attendance.take(30).map((a) {
                String status;
                if (a.attendanceValue == 1.0) status = 'Present';
                else if (a.attendanceValue == 0.5) status = 'Half Day';
                else status = 'Absent';
                
                return [
                  dateFormat.format(a.date),
                  status,
                  a.projectName ?? '-',
                ];
              }).toList(),
            ),
            
            pw.Spacer(),
            _buildReportFooter(context),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Statement_${labor.name}.pdf',
    );
    return 'Statement_Success';
  }

  static pw.Widget _buildReportFooter(pw.Context context) {
    return pw.Column(
      children: [
        pw.Divider(color: PdfColors.grey),
        pw.SizedBox(height: 5),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text("Generated by ELECTRICALROOT ERP", style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
            pw.Text("Page ${context.pageNumber} of ${context.pagesCount}", style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
          ],
        ),
      ],
    );
  }
  static String _numberToWords(int number) {
    if (number == 0) return "Zero";

    final units = ["", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten", "Eleven", "Twelve", "Thirteen", "Fourteen", "Fifteen", "Sixteen", "Seventeen", "Eighteen", "Nineteen"];
    final tens = ["", "", "Twenty", "Thirty", "Forty", "Fifty", "Sixty", "Seventy", "Eighty", "Ninety"];

    if (number < 20) {
      return units[number];
    }

    if (number < 100) {
      return "${tens[number ~/ 10]} ${units[number % 10]}".trim();
    }

    if (number < 1000) {
      return "${units[number ~/ 100]} Hundred ${_numberToWords(number % 100)}".trim();
    }

    if (number < 100000) {
      return "${_numberToWords(number ~/ 1000)} Thousand ${_numberToWords(number % 1000)}".trim();
    }

    if (number < 10000000) {
      return "${_numberToWords(number ~/ 100000)} Lakh ${_numberToWords(number % 100000)}".trim();
    }

    return "${_numberToWords(number ~/ 10000000)} Crore ${_numberToWords(number % 10000000)}".trim();
  }
  static Future<String> _generateDocumentNumber(String typeCode) async {
    final fy = FinancialYearHelper.getCurrentFY(); // "FY 24-25"
    final fyClean = fy.replaceAll('FY ', ''); // "24-25"
    final fyFull = "20$fyClean"; // "2024-25"
    final seq = await StorageService.getNextDocumentId(typeCode.replaceAll('/', '_'), fy);
    return "$typeCode / $fyFull / $seq";
  }

  static pw.Widget _buildAdvancedHeader(pw.Context context, pw.ImageProvider? logo, String title, String docNumber, CompanyProfileModel profile) {
    return pw.Column(
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            logo != null ? pw.Container(width: 60, height: 60, child: pw.Image(logo)) 
            : pw.Container(width: 60, height: 60, alignment: pw.Alignment.center, child: pw.Text("ER", style: const pw.TextStyle(fontSize: 20, color: PdfColors.grey400))),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text("ELECTRICALROOT", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18, color: PdfColors.blue900)),
                pw.Text("The Complete Electrical Lifecycle", style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                pw.Text("Licensed Electrical Contractor", style: const pw.TextStyle(fontSize: 10)),
                pw.Text("THRISSUR", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                pw.Text("Phone: +91 ${profile.phoneNumber}", style: const pw.TextStyle(fontSize: 10)),
                pw.Text("Email: ${profile.emailId}", style: const pw.TextStyle(fontSize: 10)),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Divider(thickness: 2, color: PdfColors.blue900),
        pw.SizedBox(height: 10),
        pw.Center(
          child: pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(width: 1)),
            ),
            child: pw.Text(title.toUpperCase(), style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 16)),
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Center(child: pw.Text(docNumber, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12, color: PdfColors.red900))),
        pw.SizedBox(height: 20),
      ],
    );
  }
}
