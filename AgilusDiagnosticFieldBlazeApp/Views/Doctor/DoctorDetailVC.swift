//
//  DoctorDetailVC.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 31/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import UIKit

class DoctorDetailVC: UIViewController {
    @IBOutlet var nameLbl: UILabel?
    @IBOutlet var divisionLbl: UILabel?
    @IBOutlet var divisionStack: UIStackView?
    @IBOutlet var divisionHeight: NSLayoutConstraint?
    @IBOutlet var ccCodeLbl: UILabel?
    @IBOutlet var ccCodeHeight: NSLayoutConstraint?
    @IBOutlet var ccCodeStack: UIStackView?
    @IBOutlet var genderLbl: UILabel?
    @IBOutlet var specializationLbl: UILabel?
    @IBOutlet var clientCategoryLbl: UILabel?
    @IBOutlet var codeLbl: UILabel?
    @IBOutlet var HQLbl: UILabel?
    @IBOutlet var MobileNumberLbl: UILabel?
    @IBOutlet var visitFrequencyLbl: UILabel?
    @IBOutlet var emailLbl: UILabel?
    @IBOutlet var clientCodeLbl: UILabel?
    @IBOutlet var adressView: UIView?
    @IBOutlet var adressViewHeight: NSLayoutConstraint?
    @IBOutlet var addressBtn: UIButton?
    @IBOutlet var streetLbl: UILabel?
    @IBOutlet var streetStack: UIStackView?
    @IBOutlet var cityLbl: UILabel?
    @IBOutlet var cityStack: UIStackView?
    @IBOutlet var zipLbl: UILabel?
    @IBOutlet var zipStack: UIStackView?
    @IBOutlet var stateLbl: UILabel?
    @IBOutlet var stateStack: UIStackView?
    @IBOutlet var countryLbl: UILabel?
    @IBOutlet var countryStack: UIStackView?
    var record: Doctor?
    
    var isAddressViewVisible: Bool = false {
        didSet {
            if isAddressViewVisible {
                adressView?.isHidden = false
//                adressViewHeight?.constant = 50
//                streetStack?.isHidden = true
//                zipStack?.isHidden = true
//                cityStack?.isHidden = true
//                stateStack?.isHidden = true
//                countryStack?.isHidden = true
//                divisionStack?.isHidden = true
//                ccCodeStack?.isHidden = true
            } else {
//                adressViewHeight?.constant = 238
                adressView?.isHidden = true
//                streetStack?.isHidden = false
//                zipStack?.isHidden = false
//                cityStack?.isHidden = false
//                stateStack?.isHidden = false
//                countryStack?.isHidden = false
//                divisionStack?.isHidden = false
//                ccCodeStack?.isHidden = false
            }
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUI()
        adressView?.isHidden = true
    }
    
    func setUpUI() {
        if record?.type__c == "Doctor" {
            divisionStack?.isHidden = true
            ccCodeStack?.isHidden = true
        } else {
            divisionStack?.isHidden = false
            ccCodeStack?.isHidden = false
        }
        adressView?.dropShadow()
        nameLbl?.text = record?.name
        genderLbl?.text = record?.gender__c
        specializationLbl?.text = record?.piSpecilization__c
        clientCategoryLbl?.text = record?.piClientCategory__c
        codeLbl?.text = record?.type
        HQLbl?.text = record?.reHQ__c
        MobileNumberLbl?.text = record?.phMobileNumber__c
        visitFrequencyLbl?.text = record?.piVisitPlan
        emailLbl?.text = record?.email__c
        clientCodeLbl?.text = record?.Client_Code__c
        streetLbl?.text = record?.billingStreet
        cityLbl?.text = record?.billingCity
        zipLbl?.text = record?.billingPostalCode
        stateLbl?.text = record?.billingState
        countryLbl?.text = record?.billingCountry
        divisionLbl?.text = record?.piDivision__c
        ccCodeLbl?.text = ""
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func addressViewAction() {
        isAddressViewVisible = !isAddressViewVisible
    }
}
