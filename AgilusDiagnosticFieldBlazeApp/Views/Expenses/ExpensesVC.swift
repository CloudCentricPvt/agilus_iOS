//
//  ExpensesVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 26/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class ExpensesVC: UIViewController {
    @IBOutlet var tablview: UITableView?
    @IBOutlet var searchVw: UISearchBar?
    @IBOutlet var floatingButton: UIButton?
    @IBOutlet var noDataFoundVw: UIView?
    @IBOutlet var backBtn: UIButton?
    var dateFormatter = CustomDateFormatter()
    var expense: [Expense]?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addTapGestureToDismissKeyboard()
        floatingButton?.layer.cornerRadius = 25
        tablview?.rowHeight = UITableView.automaticDimension
        tablview?.estimatedRowHeight = 75
        Utility.getAllExpense  { success in
            if success {
                self.expense = GlobalData.allExpense
                if self.expense?.count ?? 0 > 0 {
                    DispatchQueue.main.async {
                        self.tablview?.reloadData()
                        self.noDataFoundVw?.isHidden = true
                    }
                } else {
                    DispatchQueue.main.async {
                        self.noDataFoundVw?.isHidden = false
                        self.tablview?.isHidden = true
                    }
                }
            }
        }
    }
    
    func addTapGestureToDismissKeyboard() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func addIconaAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Expenses", bundle: storyboardBundle)
        let createNewTask = storyboard.instantiateViewController(withIdentifier: "CreateExpenses") as! CreateExpenses
        self.navigationController?.pushViewController(createNewTask, animated: true)
    }
}

extension ExpensesVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return expense?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ExpensesCell", for: indexPath) as? ExpensesCell else {
            return UITableViewCell()
        }
        cell.reqApprovalBtn?.isHidden = true
        let expenseDict = expense?[indexPath.row]
        cell.nameLabl?.text = expenseDict?.owner?.name
        cell.nameCodeLabl?.text = expenseDict?.name
        cell.dateLbl?.text =  "\(expenseDict?.startDate ?? EMPTY) \(expenseDict?.endDate ?? EMPTY)"
        let status = expenseDict?.approvalStatus
        if status == "Pending" {
            cell.statusLbl?.text = "Pending"
        } else if status == "Approved" {
            cell.statusLbl?.text = "Approved"
        } else {
            cell.statusLbl?.text = "Draft"
            cell.reqApprovalBtn?.isHidden = false
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let expenseDict = expense?[indexPath.row]
        let status = expenseDict?.approvalStatus
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Expenses", bundle: storyboardBundle)
        let detailVC = storyboard.instantiateViewController(withIdentifier: "ExpensesDetailsView") as! ExpensesDetailsView
        detailVC.expenseDict = expenseDict
        self.navigationController?.pushViewController(detailVC, animated: true)
    }
}

class ExpensesCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var nameCodeLabl: UILabel?
    @IBOutlet var nameLabl: UILabel?
    @IBOutlet var statusLbl: UILabel?
    @IBOutlet var dateLbl: UILabel?
    @IBOutlet var reqApprovalBtn: UIButton?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        reqApprovalBtn?.layer.cornerRadius = 8
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}
