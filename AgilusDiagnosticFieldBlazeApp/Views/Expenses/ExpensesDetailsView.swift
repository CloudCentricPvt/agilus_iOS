//
//  ExpensesDetailsView.swift
//  FieldBlaze
//
//  Created by Sakshi on 26/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class ExpensesDetailsView: UIViewController {
    @IBOutlet var userNameLbl: UILabel?
    @IBOutlet var startDateLbl: UILabel?
    @IBOutlet var endDateLbl: UILabel?
    @IBOutlet var approvalStatusLbl: UILabel?
    @IBOutlet var noDataFoundVw: UIView?
    @IBOutlet var addExpenseBtn: UIButton?
    @IBOutlet var tableVw: UITableView?
    var expenseDict: Expense?
    var expenseLineItem: [ExpenseLineItem]?
    var dateFormatter = CustomDateFormatter()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUI()
    }
    
    func setUpUI() {
        userNameLbl?.text = expenseDict?.owner?.name
        startDateLbl?.text = expenseDict?.startDate
        endDateLbl?.text = expenseDict?.endDate
        approvalStatusLbl?.text = expenseDict?.approvalStatus
        Utility.getExpenseLineItem(expenseId: expenseDict?.id ?? EMPTY) { success in
            if success {
                self.expenseLineItem = GlobalData.allExpenseLineItem
                DispatchQueue.main.async {
                    if self.expenseLineItem?.count ?? 0 > 0 {
                        self.tableVw?.reloadData()
                        self.noDataFoundVw?.isHidden = true
                    } else {
                        self.noDataFoundVw?.isHidden = false
                        self.tableVw?.isHidden = true
                    }
                }
            }
        }
    }
    
    @IBAction func addExpenseItemsAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Expenses", bundle: storyboardBundle)
        let addExpenseVC = storyboard.instantiateViewController(withIdentifier: "AddExpenseVC") as! AddExpenseVC
        addExpenseVC.startDate = expenseDict?.startDate
        addExpenseVC.endDate = expenseDict?.endDate
        addExpenseVC.expenseId = expenseDict?.id ?? EMPTY
        addExpenseVC.completionaHandler = { refreshTableView in
            self.setUpUI()
        }
        self.navigationController?.pushViewController(addExpenseVC, animated: true)
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
}

extension ExpensesDetailsView: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return expenseLineItem?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ExpenseLineItemCell", for: indexPath) as? ExpenseLineItemCell else {
            return UITableViewCell()
        }
        let expenseDict = expenseLineItem?[indexPath.row]
        cell.userNameLbl?.text = expenseDict?.name
        cell.expenseTypeLbl?.text = expenseDict?.expenseType
        cell.expenseDateLbl?.text = expenseDict?.expenseDate
        cell.amountLbl?.text = "5000.0"
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
    }
}

class ExpenseLineItemCell: UITableViewCell {
    @IBOutlet var userNameLbl: UILabel?
    @IBOutlet var expenseTypeLbl: UILabel?
    @IBOutlet var expenseDateLbl: UILabel?
    @IBOutlet var amountLbl: UILabel?
    @IBOutlet var vw: UIView?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}
