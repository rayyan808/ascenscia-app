import 'package:elementa/app/modules/agreement/controllers/agreement_controller.dart';
import 'package:elementa/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AgreementView extends StatefulWidget {
  @override
  _AgreementViewState createState() => _AgreementViewState();
}

class _AgreementViewState extends State<AgreementView> {
  AgreementController controller = Get.find();
  // By defaut, the checkbox is unchecked and "agree" is "false"
  bool agree = false;

  // This function is triggered when the button is clicked
  void _agreeAndSave() {
    controller.agreed();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(20),
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: UiConstants.mainBackgroundGradient),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                  children: <Widget>[
                    Text("Beta Test Agreement",
                        style: TextStyle(fontSize: 24)),
                    SizedBox(
                      height: 40,
                    ),

                    // SCOPE //

                    Text("1. SCOPE OF THIS AGREEMENT",
                        style: TextStyle(fontSize: 20)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("The Software accompanying this Agreement as a pre-release copy and all affiliated materials, including documentation and information (collectively the “Software”), is copyrighted. Scope of this agreement is the licensing (not selling) of the “Software” to You, as the ‘user’ (either an individual or an entity). ELEMENTA LABS B.V.  reserves all rights not expressly granted.",
                        style: TextStyle(fontSize: 16)),
                    SizedBox(
                      height: 20,
                    ),

                    // ELIGIBILITY //

                    Text("2. ELIGIBILITY",
                        style: TextStyle(fontSize: 20)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("Please read and agree to the following terms and conditions, if you wish to be eligible to participate in the Closed Beta Testing. However, we do not guarantee that you will be selected to participate in the Beta Testing. All applicants are required to have an Elementa ID prior to submitting their application.\n \nBY SELECTING THE “ACCEPT” BUTTON, YOU ACKNOWLEDGE THAT: (1) YOU ARE 13 YEARS OF AGE OR OLDER, AND IF YOU ARE BETWEEN AGE 13 and 18, YOU HAVE OBTAINED CONSENT FROM YOUR PARENT OR GUARDIAN; AND (2) YOU HAVE READ, UNDERSTOOD, AND ACCEPTED THE TERMS AND CONDITIONS OF THIS AGREEMENT.",
                        style: TextStyle(fontSize: 16)),
                    SizedBox(
                      height: 20,
                    ),

                    // COPYRIGHT //


                    Text("3. COPYRIGHT",
                        style: TextStyle(fontSize: 20)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("Ownership and Copyright of Elementa and all copies thereof remain with ELEMENTA LABS B.V. and/or its suppliers. The Software is copyrighted and is protected by United States copyright laws and international treaty provisions. The user will not remove copyright notices from the Software. User agrees to prevent any unauthorized copying of the Software. Except as expressly provided herein, ELEMENTA LABS B.V. does not grant any express or implied right to you under ELEMENTA LABS B.V. patents, copyrights, trademarks, or trade secret information.",
                        style: TextStyle(fontSize: 16)),

                    // LICENCE AGREEMENT //

                    SizedBox(
                      height: 20,
                    ),
                    Text("4. LICENCE AGREEMENT",
                        style: TextStyle(fontSize: 20)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("Limited License. You are entitled to access, download or install, and operate the Software solely for the purposes of performing your obligations under this Agreement. You may not sell, license, or transfer the Software, or reproductions of the Software to other parties In any way. You may download or Install, and operate the Software on Android and iOS devices linked to the email address provided on sign-up.",
                        style: TextStyle(fontSize: 16)),

                    //  BETA DISCLAIMER //

                    SizedBox(
                      height: 20,
                    ),
                    Text("5. BETA DISCLAIMER",
                        style: TextStyle(fontSize: 20)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("Limitation on Liability Provision of any Software under this Agreement is experimental and shall not create any obligation for ELEMENTA LABS B.V. to continue to develop, productize, support, repair, offer for sale or in any other way continue to provide or develop Software either to the user or to any other party.\n\nTHE Software IS PROVIDED “AS IS” WITHOUT ANY EXPRESS OR IMPLIED WARRANTY OF ANY KIND INCLUDING WARRANTIES OF MERCHANTABILITY OR FITNESS FOR ANY PARTICULAR PURPOSE. IN NO EVENT SHALL ELEMENTA LABS B.V. OR ITS SUPPLIERS BE LIABLE FOR ANY DAMAGES WHATSOEVER (INCLUDING, WITHOUT LIMITATION, DAMAGES FOR LOSS OF PROFITS, BUSINESS INTERRUPTION, LOSS OF INFORMATION) ARISING OUT OF THE USE OF OR INABILITY TO USE THE SOFTWARE, EVEN IF ELEMENTA LABS B.V. HAS BEEN ADVISED OF THE POSSIBILITY OF SUCH DAMAGES.",
                        style: TextStyle(fontSize: 16)),

                    // TERM AND TERMINATION //

                    SizedBox(
                      height: 20,
                    ),
                    Text("6. TERM AND TERMINATION",
                        style: TextStyle(fontSize: 20)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("Unless otherwise terminated as specified under this Agreement. Users rights with respect to the Beta Software will terminate upon the earlier of (a) the initial commercial release by ELEMENTA LABS B.V. of a generally available version of the Beta Software or (b) automatic expiration of the Beta Software based on the system date. Either party may terminate this Agreement at any time for any reason or no reason by providing the other party advance written notice thereof. ELEMENTA LABS B.V. shall immediately terminate this Agreement and any user rights with respect to the Beta Software without notice in the event of improper disclosure of ELEMENTA LABS B.V. Beta Software as specified under Section 7 (Confidentiality) below. Upon any expiration or termination of this Agreement, the rights and licenses granted to user under this Agreement shall immediately terminate, and user shall immediately cease using, and will return to ELEMENTA LABS B.V. (or, at ELEMENTA LABS B.V. request, destroy), the Beta Software, Documentation, and all other tangible items in user’s possession or control that are proprietary to or contain Confidential Information. The rights and obligations of the parties set forth in Sections 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 and 12 shall survive termination or expiration of this Agreement for any reason.",
                        style: TextStyle(fontSize: 16)),

                    // NON DISCLOSURE AGREEMENT & CONFIDENTIALITY //

                    SizedBox(
                      height: 20,
                    ),
                    Text("7. NON DISCLOSURE AGREEMENT & CONFIDENTIALITY",
                        style: TextStyle(fontSize: 20)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("The user will not disclose Software or any comments regarding Software to any third party without the prior written approval of ELEMENTA LABS B.V. The user will maintain the confidentiality of Software with at least the same degree of care that you use to protect your own confidential and proprietary information, but not less than a reasonable degree of care under the circumstances. The user will not be liable for the disclosure of any confidential information which is:\n\n(a.) in the public domain other than by a breach of this Agreement on Tester’s part; or (b.) rightfully received from a third party without any obligation of confidentiality; or (c.) rightfully known to user without any limitation on use or disclosure prior to its receipt from ELEMENTA LABS B.V.; or (d.) generally made available to third parties by ELEMENTA LABS B.V. without restriction on disclosure.",
                        style: TextStyle(fontSize: 16)),

                    // 8. FEEDBACK //

                    SizedBox(
                      height: 20,
                    ),
                    Text("8. FEEDBACK",
                        style: TextStyle(fontSize: 20)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("User agrees to report any flaws, errors or imperfections discovered in any software or other materials where the user has been granted access to the Beta Test. User understands that prompt and accurate reporting is the purpose of the Beta Tests and undertakes to use best efforts to provide frequent reports on all aspects of the Software both positive and negative and acknowledges that any improvements, modifications and changes arising from or in connection with the user’s contribution to the Software, remain or become the exclusive property of ELEMENTA LABS B.V.",
                        style: TextStyle(fontSize: 16)),

                    // 9. PRIVACY POLICY //

                    SizedBox(
                      height: 20,
                    ),
                    Text("9. PRIVACY POLICY",
                        style: TextStyle(fontSize: 20)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("At ELEMENTA LABS B.V., accessible from elementalabs.com, one of our main priorities is the privacy of our visitors. This Privacy Policy document contains types of information that is collected and recorded by Elementa and how we use it.\n\nIf you have additional questions or require more information about our Privacy Policy, do not hesitate to contact us.",
                        style: TextStyle(fontSize: 16)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("9.1 General Data Protection Regulation (GDPR)",
                        style: TextStyle(fontSize: 18)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("We are a Data Controller of your information. ELEMENTA LABS B.V. legal basis for collecting and using the personal information described in this Privacy Policy depends on the Personal Information we collect and the specific context in which we collect the information:",
                        style: TextStyle(fontSize: 16)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("\u2022 ELEMENTA LABS B.V. needs to perform a contract with you \n \u2022 You have given ELEMENTA LABS B.V. permission to do so \n \u2022 Processing your personal information is in ELEMENTA LABS B.V. legitimate interests\n \u2022 ELEMENTA LABS B.V. needs to comply with the law",
                        style: TextStyle(fontSize: 16)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("ELEMENTA LABS B.V. will retain your personal information only for as long as is necessary for the purposes set out in this Privacy Policy. We will retain and use your information to the extent necessary to comply with our legal obligations, resolve disputes, and enforce our policies.\n\n If you are a resident of the European Economic Area (EEA), you have certain data protection rights. If you wish to be informed what Personal Information we hold about you and if you want it to be removed from our systems, please contact us.\n\nIn certain circumstances, you have the following data protection rights:",
                        style: TextStyle(fontSize: 16)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("\u2022The right to access, update or to delete the information we have on you.\n \u2022 The right of rectification.\n \u2022   The right to object.\n \u2022   The right of restriction.\n \u2022   The right to data portability\n \u2022   The right to withdraw consent",
                        style: TextStyle(fontSize: 16)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("9.2 Log Files",
                        style: TextStyle(fontSize: 18)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("ELEMENTA LABS B.V. follows a standard procedure of using log files. These files log visitors when they visit websites. All hosting companies do this and a part of hosting services' analytics. The information collected by log files include internet protocol (IP) addresses, browser type, Internet Service Provider (ISP), date and time stamp, referring/exit pages, and possibly the number of clicks. These are not linked to any information that is personally identifiable. The purpose of the information is for analyzing trends, administering the site, tracking users' movement on the website, and gathering demographic information.",
                        style: TextStyle(fontSize: 16)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("9.3 Audio and transcriptions",
                        style: TextStyle(fontSize: 18)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("ELEMENTA LABS B.V. saves audio logs and transcriptions to improve our machine learning models. These audio files are anonymous and can be never tracked back to users. After using these files they will be deleted from the storage within 30 days.",
                        style: TextStyle(fontSize: 16)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("9.4 Privacy Policies",
                        style: TextStyle(fontSize: 18)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("You may consult this list to find the Privacy Policy for each of the advertising partners of ELEMENTA LABS B.V.\n\nThird-party ad servers or ad networks uses technologies like cookies, JavaScript, or Web Beacons that are used in their respective advertisements and links that appear on ELEMENTA LABS B.V., which are sent directly to users' browser. They automatically receive your IP address when this occurs. These technologies are used to measure the effectiveness of their advertising campaigns and/or to personalize the advertising content that you see on websites that you visit.\n\nNote that ELEMENTA LABS B.V. has no access to or control over these cookies that are used by third-party advertisers.",
                        style: TextStyle(fontSize: 16)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("9.5 Third Party Privacy Policies",
                        style: TextStyle(fontSize: 18)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("ELEMENTA LABS B.V.'s Privacy Policy does not apply to other advertisers or websites. Thus, we are advising you to consult the respective Privacy Policies of these third-party ad servers for more detailed information. It may include their practices and instructions about how to opt-out of certain options.\n\nYou can choose to disable cookies through your individual browser options. To know more detailed information about cookie management with specific web browsers, it can be found at the browsers' respective websites.",
                        style: TextStyle(fontSize: 16)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("9.6 Children's Information",
                        style: TextStyle(fontSize: 18)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("Another part of our priority is adding protection for children while using the internet. We encourage parents and guardians to observe, participate in, and/or monitor and guide their online activity.\n\nElementa does not knowingly collect any Personal Identifiable Information from children under the age of 13. If you think that your child provided this kind of information on our website, we strongly encourage you to contact us immediately and we will do our best efforts to promptly remove such information from our records.",
                        style: TextStyle(fontSize: 16)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("9.7 Online Privacy Policy Only ",
                        style: TextStyle(fontSize: 18)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("Our Privacy Policy applies only to our online activities and is valid for users of our application with regards to the information that they shared and/or collect in Elementa. This policy is not applicable to any information collected offline or via channels other than this application.",
                        style: TextStyle(fontSize: 16)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("9.8 Consent",
                        style: TextStyle(fontSize: 18)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("By using our application, you hereby consent to our Privacy Policy and agree to its terms.",
                        style: TextStyle(fontSize: 16)),


                    // 10. MODIFICATION //

                    SizedBox(
                      height: 20,
                    ),
                    Text("10. MODIFICATION",
                        style: TextStyle(fontSize: 20)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("This is the entire agreement between the parties relating to the subject matter hereof and all other terms are rejected. No waiver or modification of this Beta Agreement shall be valid unless in writing signed by each party. The waiver of a breach of any term hereof shall in no way be construed as a waiver of any term or other breach hereof. If any provision of this Beta Agreement is held by a court of competent jurisdiction to be contrary to law the remaining provisions of this Beta Agreement shall remain in full force and effect.",
                        style: TextStyle(fontSize: 16)),

                    // 11. NO ASSIGNMENT //

                    SizedBox(
                      height: 20,
                    ),
                    Text("11. NO ASSIGNMENT",
                        style: TextStyle(fontSize: 20)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("This Beta Agreement is personal to Tester. Tester shall not assign or otherwise transfer any rights or obligations under this Agreement.",
                        style: TextStyle(fontSize: 16)),

                    // 12. SEVERABILITY //

                    SizedBox(
                      height: 20,
                    ),
                    Text("12. SEVERABILITY",
                        style: TextStyle(fontSize: 20)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("If any provision of this Beta Agreement shall be found by a court to be void, invalid or unenforceable, the same shall be reformed to comply with applicable law or stricken if not so conformable, so as not to affect the validity or enforceability of this Beta Agreement. ",
                        style: TextStyle(fontSize: 16)),

                    // 13. CHOICE OF LAW AND DISPUTES //

                    SizedBox(
                      height: 20,
                    ),
                    Text("13. CHOICE OF LAW AND DISPUTES",
                        style: TextStyle(fontSize: 20)),
                    SizedBox(
                      height: 20,
                    ),
                    Text("All disputes arising out of or in connection with this agreement will be resolved by the Amsterdam District Court following proceedings in English before the Chamber for International Commercial Matters (“Netherlands Commercial Court” or “NCC District Court”), to the exclusion of the jurisdiction of any other courts. An action for interim measures, including protective measures, available under Dutch law may be brought in the NCC's Court in Summary Proceedings (CSP) in proceedings in English. Any appeals against NCC or CSP judgments will be submitted to the Amsterdam Court of Appeal’s Chamber for International Commercial Matters (“Netherlands Commercial Court of Appeal” or “NCCA”). The NCC Rules of Procedure apply.",
                        style: TextStyle(fontSize: 16)),

                  ],
                ))),
              Material(
                child: Checkbox(
                  value: agree,
                  onChanged: (value) {
                    setState(() {
                      agree = value ?? false;
                    });
                  },
                ),
              ),
              Text(
                'I have read and accept terms and conditions',
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(
                height: 20,
              ),
              ElevatedButton(
                  onPressed: agree ? _agreeAndSave : null, child: Text('Continue')
              ),
            ],
          ),
        ),
      ),
    );
  }
}
