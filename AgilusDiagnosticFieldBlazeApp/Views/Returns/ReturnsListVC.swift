//
//  ReturnsListVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 05/06/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class ReturnsListVC: UIViewController {
    @IBOutlet var tablview: UITableView?
    @IBOutlet var searchVw: UISearchBar?
    @IBOutlet var floatingButton: UIButton?
    @IBOutlet var noDataFoundVw: UIView?
    @IBOutlet var backBtn: UIButton?
    var dateFormatter = CustomDateFormatter()
    var returns: [Returns]?
    var customer = Doctor(dict: [:])
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addTapGestureToDismissKeyboard()
        floatingButton?.layer.cornerRadius = 25
        tablview?.rowHeight = UITableView.automaticDimension
        tablview?.estimatedRowHeight = 60
        Utility.getAllReturns { success in
            if success {
                self.returns = GlobalData.allReturns
                if self.returns?.count ?? 0 > 0 {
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
        let storyboard = UIStoryboard(name: "Returns", bundle: storyboardBundle)
        let createBeatPlanVC = storyboard.instantiateViewController(withIdentifier: "CreateReturnVC") as! CreateReturnVC
        self.navigationController?.pushViewController(createBeatPlanVC, animated: true)
    }
}

extension ReturnsListVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return returns?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "ReturnsListCell", for: indexPath) as? ReturnsListCell else {
            return UITableViewCell()
        }
        let returnsDict = returns?[indexPath.row]
        cell.nameLabl?.text = returnsDict?.name
        cell.dateLbl?.text = returnsDict?.account?.name
        cell.subHeadingLabl?.text = returnsDict?.date
        cell.configure(with: UIImage(named: "TableviewCellBackground"))
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let returnsDict = returns?[indexPath.row]
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
        let detailVC = storyboard.instantiateViewController(withIdentifier: "DetailVC") as! DetailVC
        detailVC.returns = returnsDict
        detailVC.isReturns = true
        self.navigationController?.pushViewController(detailVC, animated: true)
    }
}

class ReturnsListCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var nameLabl: UILabel?
    @IBOutlet var dateLbl: UILabel?
    @IBOutlet var subHeadingLabl: UILabel?
    @IBOutlet var imgView: UIImageView?
    @IBOutlet var imageHeightConstraint: NSLayoutConstraint?
    private let bgImageView = UIImageView()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
        setupBackgroundImage()
        setupStyle()
    }
    private func setupBackgroundImage() {
        vw?.insertSubview(bgImageView, at: 0)
        
        bgImageView.translatesAutoresizingMaskIntoConstraints = false
        bgImageView.contentMode = .scaleToFill
        bgImageView.clipsToBounds = true
        
        bgImageView.setContentHuggingPriority(.defaultLow, for: .vertical)
        bgImageView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        guard let vw = vw else { return }
        NSLayoutConstraint.activate([
            bgImageView.topAnchor.constraint(equalTo: vw.topAnchor),
            bgImageView.bottomAnchor.constraint(equalTo: vw.bottomAnchor),
            bgImageView.leadingAnchor.constraint(equalTo: vw.leadingAnchor),
            bgImageView.trailingAnchor.constraint(equalTo: vw.trailingAnchor)
        ])
    }
    
    private func setupStyle() {
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor.lightGray.cgColor
        vw?.layer.masksToBounds = true
    }
    
    func configure(with image: UIImage?) {
        bgImageView.image = image
    }
}
