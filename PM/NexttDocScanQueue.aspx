<%@ Page Language="VB" AutoEventWireup="false" CodeFile="NexttDocScanQueue.aspx.vb"
    Inherits="NexttDocScanQueue" %>

<%@ Register Src="~/Tools/ucSelectStudent.ascx" TagName="SelectStudent" TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucInsuranceInfoClient.ascx" TagName="InsuranceInfoClient"
    TagPrefix="UC" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <title></title>
</head>
<body>
    <form id="form1" runat="server">
    <telerik:RadScriptManager ID="rsmralpNexttDocScanner" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpNexttDocScanner" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramNexttDocScanner" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblNexttDocScanner">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblNexttDocScanner" LoadingPanelID="ralpNexttDocScanner" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbNexttDocScanner" runat="server">
        <script type="text/javascript">
            var browserWinHeight, browserWinWidth;

            function pageLoad() {
                //            PageMethods.GetInsImage(function GetImageSuccess(result) {
                //                alert("Start");
                //               // document.getElementById("imgFront").src = result;
                //                alert("End");
                //            }, function GetImageFailure(result) {
                //                alert(result.get_message());
                //            });

            }
            function ibSearchCustomer_OnClientClick(stuID, grpID, itemIndex) {
                var rgNexttDocScanner = $find("<%=  rgNexttDocScanner.ClientID %>");
                rgNexttDocScanner.get_masterTableView().clearSelectedItems();
                rgNexttDocScanner.get_masterTableView().get_dataItems()[itemIndex].set_selected(true);
                ucSelectStudents("");
                $find("<%= ucSelectStudent.ClientID %>" + "_rwStudents").set_height(300 + "px");
                $find("<%= ucSelectStudent.ClientID %>" + "_rwStudents").set_width(640 + "px");
                return false;
            }

            function ucSelectedStudentDetails(SelStuID) {
                document.getElementById("<%= hfSelStuID.ClientID %>").value = SelStuID;
                document.getElementById("<%= hfSearchFromStudent.ClientID %>").value = "Yes";
                var nexttDocScanId = $find("<%=  rgNexttDocScanner.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("nextt_doc_scan_id");
                PageMethods.GetStuGrpId(SelStuID, nexttDocScanId, function StuGrpIdSuccess(StuGrpID) {
                    if (StuGrpID[0] == "SUCCESS") {
                        $telerik.findElement($find("rgNexttDocScanner").get_masterTableView().get_selectedItems()[0].get_element(), "lblFoundStuInfo").innerHTML = StuGrpID[2];
                        showInsurance(SelStuID, StuGrpID[1]);
                    }
                    else {
                        alert(StuGrpID[0]);
                    }


                }
           , function StuGrpIdFailure(result) {
               alert(result.get_message());
           });
            }

            function ucSelStudentWindowClose() {

            }

            function imgbtnInsurance_OnClick(stuID, grpID, itemIndex) {
                document.getElementById("<%= hfSearchFromStudent.ClientID %>").value == "No"
                var rgNexttDocScanner = $find("<%=  rgNexttDocScanner.ClientID %>");
                rgNexttDocScanner.get_masterTableView().clearSelectedItems();
                rgNexttDocScanner.get_masterTableView().get_dataItems()[itemIndex].set_selected(true);
                showInsurance(stuID, grpID);
                return false;
            }

            function hexToBase64(str) {
                return btoa(String.fromCharCode.apply(null, str.replace(/\r|\n/g, "").replace(/([\da-fA-F]{2}) ?/g, "0x$1 ").replace(/ +$/, "").split(" ")));
            }

            function showInsurance(stuID, grpID) {
                $find("<%= ralpNexttDocScanner.ClientID %>").show("<%= tblNexttDocScanner.ClientID %>");
                var itemIndex = $find("rgNexttDocScanner").get_masterTableView().get_selectedItems()[0].get_itemIndex();
                document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfStudentid").value = stuID;
                document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfSelectedGrpID").value = grpID;
                document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfAddInsurance").value = "Yes";
                document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfFrontFileName").value = "NexttDocScanFrontImage.jpg";
                document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfIFrontFileName").value = "NexttDocScanFrontImage.jpg";
                document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfBackFileName").value = "NexttDocScanFrontImage.jpg";
                document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfIBackFileName").value = "NexttDocScanFrontImage.jpg";
                //                document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfFrontFileBase64").value =  $telerik.findElement($find("rgNexttDocScanner").get_masterTableView().get_dataItems()[itemIndex].get_element(), "hfFrontImageBase64").value;
                //                document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfBackFileBase64").value = "data:image/png;base64," + $telerik.findElement($find("rgNexttDocScanner").get_masterTableView().get_dataItems()[itemIndex].get_element(), "hfBackImageBase64").value;

                document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfNextDocID").value = $find("<%= rgNexttDocScanner.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("nextt_doc_scan_id");

                PageMethods.InsuranceGetImage($find("<%= rgNexttDocScanner.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("nextt_doc_scan_id"),
                function InsuranceGetImageSuccess(ImageDetails) {
                    if (ImageDetails.length > 0) {
                        if (ImageDetails[0].ErrorMsg == "SUCCESS") {
                            document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfFrontFileBase64").value = "data:image/jpg;base64," + ImageDetails[0].Frontimage;
                            document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfBackFileBase64").value = "data:image/jpg;base64," + ImageDetails[0].BackImage;
                            $find("rwInsurance").set_width(browserWinWidth - 95);
                            $find("rwInsurance").set_height(browserWinHeight - 60);
                            $find("<%= rwInsurance.ClientID %>").set_title("Student Insurance Info");
                            $find("<%= ralpNexttDocScanner.ClientID %>").hide("<%= tblNexttDocScanner.ClientID %>");
                            $find("<%= rwInsurance.ClientID %>").show();
                            ucInsuranceInfoClient_ClientLoad();
                        }
                        else {
                            $find("<%= ralpNexttDocScanner.ClientID %>").hide("<%= tblNexttDocScanner.ClientID %>");
                            alert(ImageDetails[0].ErrorMsg);
                        }
                    }
                }, function InsuranceGetImageFailure(ImageDetails) {
                    alert(ImageDetails.get_message());
                    $find("<%= ralpNexttDocScanner.ClientID %>").hide("<%= tblNexttDocScanner.ClientID %>");
                });


                var studentInfo = $telerik.findElement($find("rgNexttDocScanner").get_masterTableView().get_selectedItems()[0].get_element(), "lblStuName").innerHTML + " #$   ** ID: *$  " +
                                                $telerik.findElement($find("rgNexttDocScanner").get_masterTableView().get_selectedItems()[0].get_element(), "lblStudentId").innerHTML + " #$ " +
                                                $telerik.findElement($find("rgNexttDocScanner").get_masterTableView().get_selectedItems()[0].get_element(), "lblSchoolName").innerHTML;
                document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfStudentInfo").value = studentInfo;
                var foundStudentInfo = $telerik.findElement($find("rgNexttDocScanner").get_masterTableView().get_selectedItems()[0].get_element(), "lblFoundStuInfo").innerHTML;
                foundStudentInfo = foundStudentInfo.replace(" <br> ", " #$ ").replace(" <br> ", " #$ ").replace(" <br> ", " #$ ").replace(" <br> ", " #$ ");
                foundStudentInfo = foundStudentInfo.replace(" <b> ", " ** ").replace(" <b> ", " ** ").replace(" <b> ", " ** ");
                foundStudentInfo = foundStudentInfo.replace(" </b> ", " *$ ").replace(" </b> ", " *$ ").replace(" </b> ", " *$ ");
                document.getElementById("<%= ucInsuranceInfoClient.ClientID %>" + "_hfFoundStudentInfo").value = foundStudentInfo;

            }

            function ucInsuranceClientClose() {

                $find("<%= ralpNexttDocScanner.ClientID %>").hide("<%= tblNexttDocScanner.ClientID %>");
                $find("<%= rwInsurance.ClientID %>").close();
                return false;

            }

            function rwInsurance_OnClientClose() {
                //                if (document.getElementById("<%= hfSearchFromStudent.ClientID %>").value == "Yes") {
                //                    document.getElementById("<%= btnReset.ClientID %>").click();
                //                }
                document.getElementById("<%= btnReset.ClientID %>").click();
            }

            function rwInsurance_OnClientShow() {
            }

            function rgNexttDocScanner_OnGridCreated(sender, args) {
                if (typeof (window.innerWidth) == 'number') {
                    //Non-IE                  
                    browserWinHeight = window.innerHeight;
                    browserWinWidth = window.innerWidth;
                } else if (document.documentElement && (document.documentElement.clientWidth || document.documentElement.clientHeight)) {
                    //IE 6+ in 'standards compliant mode'                   
                    browserWinHeight = document.documentElement.clientHeight;
                    browserWinWidth = document.documentElement.clientWidth;
                } else if (document.body && (document.body.clientWidth || document.body.clientHeight)) {
                    //IE 4 compatible                  
                    browserWinHeight = document.body.clientHeight;
                    browserWinWidth = document.body.clientWidth;
                }
                var otherCtrlHt = 180;
                var decideHt = browserWinHeight - otherCtrlHt;

                var scrollArea = sender.GridDataDiv;
                var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                if (decideHt > dataHeight) {
                    scrollArea.style.height = dataHeight + 17 + "px";
                }
                else {
                    scrollArea.style.height = decideHt + 17 + "px";
                }              
            }

            function imgPendingComplete_OnClientClick(nexttDocScanId, stuName, itemIndex, btnType) {
                var rgNexttDocScanner = $find("<%=  rgNexttDocScanner.ClientID %>");
                rgNexttDocScanner.get_masterTableView().clearSelectedItems();
                rgNexttDocScanner.get_masterTableView().get_dataItems()[itemIndex].set_selected(true);
                var alertMsg = ""
                if (btnType == "complete") {
                    alertMsg = "Are you sure you want to complete " + stuName + " Insurance Detail?"
                }
                else if (btnType == "pending") {
                    alertMsg = "Are you sure you want to change  " + stuName + " Insurance Detail to New status?"
                }
                else if (btnType = "new") {
                    alertMsg = "Are you sure you want to change " + stuName + " Insurance Detail to Pending status?"
                }

                if (confirm(alertMsg)) {
                    return true;
                }
                else {
                    return false;
                }
            }

            function showNextDocImage(Images) {

                HTMLstring = '<HTML>\n';
                HTMLstring += '<HEAD>\n';
                HTMLstring += '<TITLE>New Document</TITLE>\n';
                HTMLstring += "<SCRIPT type='text/javascript' src='../Styles/Zoom.js'>\n";
                HTMLstring += "<\/SCRIPT>\n";
                HTMLstring += '</HEAD>\n';
                HTMLstring += '<BODY>\n';
                HTMLstring += '<TABLE>';
                HTMLstring += '<TR>';
                HTMLstring += '<TD >';
                HTMLstring += '<LABEL >Zoom In</LABEL>';
                HTMLstring += '</TD>';
                HTMLstring += '<TD >';
                HTMLstring += "<img ID='ZoomIn', src='../Picture/zoomInUp.png', onclick='ZoomImages(this)',width='100px',height='100px'/>\n";
                HTMLstring += '</TD>';
                HTMLstring += '<TD >';
                HTMLstring += '</TD>';
                HTMLstring += '<TD >';
                HTMLstring += '<LABEL>Zoom Out</LABEL>';
                HTMLstring += '</TD>';
                HTMLstring += '<TD >';
                HTMLstring += "<img ID='ZoomOut', src='../Picture/zoomOutUp.png', onclick='ZoomOutImages(this)',width='100px',height='100px'/>\n";
                HTMLstring += '</TD>';
                HTMLstring += '</TR>';
                HTMLstring += '</TABLE>';
                HTMLstring += '<STYLE>img { width:100%; height:90%; overflow:auto; zoom:normal;} </STYLE>';
                HTMLstring += "<img ID='imgOriginal', src='" + Images + "' ,onclick='return ImageClicking(this)'/>\n";
                HTMLstring += '</BODY>\n';
                HTMLstring += '</HTML>';
                newwindow = window.open("", "", "width=600,height=400,resizable=yes,scrollbars=yes");
                newdocument = newwindow.document;
                newdocument.write(HTMLstring);
                newdocument.close();

            }

            function lnkBackImage_OnClientClick(nexttDocScanId, itemIndex) {

                $find("<%= rgNexttDocScanner.ClientID %>").get_masterTableView().clearSelectedItems();
                $find("<%= rgNexttDocScanner.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].set_selected(true);

                PageMethods.InsuranceGetImage($find("<%= rgNexttDocScanner.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("nextt_doc_scan_id"),
                function NexttGetBackImageSuccess(ImageDetails) {
                    if (ImageDetails.length > 0) {
                        if (ImageDetails[0].ErrorMsg == "SUCCESS") {
                            var BackImage = "data:image/jpg;base64," + ImageDetails[0].BackImage;
                            $find("<%= ralpNexttDocScanner.ClientID %>").hide("<%= tblNexttDocScanner.ClientID %>");
                            showNextDocImage(BackImage);
                            return false;
                        }
                        else {
                            $find("<%= ralpNexttDocScanner.ClientID %>").hide("<%= tblNexttDocScanner.ClientID %>");
                            alert(ImageDetails[0].ErrorMsg);
                        }
                    }
                }, function NexttGetBackImageFailure(ImageDetails) {
                    alert(ImageDetails.get_message());
                    $find("<%= ralpNexttDocScanner.ClientID %>").hide("<%= tblNexttDocScanner.ClientID %>");
                });

            }

            function lnkFrontImage_OnClientClick(nexttDocScanId, itemIndex) {

                $find("<%= rgNexttDocScanner.ClientID %>").get_masterTableView().clearSelectedItems();
                $find("<%= rgNexttDocScanner.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].set_selected(true);

                PageMethods.InsuranceGetImage($find("<%= rgNexttDocScanner.ClientID %>").get_masterTableView().get_dataItems()[itemIndex].getDataKeyValue("nextt_doc_scan_id"),
                function NexttGetImageSuccess(ImageDetails) {
                    if (ImageDetails.length > 0) {
                        if (ImageDetails[0].ErrorMsg == "SUCCESS") {
                            var FrontImage = "data:image/jpg;base64," + ImageDetails[0].Frontimage;
                            $find("<%= ralpNexttDocScanner.ClientID %>").hide("<%= tblNexttDocScanner.ClientID %>");
                            showNextDocImage(FrontImage);
                            return false;
                        }
                        else {
                            $find("<%= ralpNexttDocScanner.ClientID %>").hide("<%= tblNexttDocScanner.ClientID %>");
                            alert(ImageDetails[0].ErrorMsg);
                        }
                    }
                }, function NexttGetImageFailure(ImageDetails) {
                    alert(ImageDetails.get_message());
                    $find("<%= ralpNexttDocScanner.ClientID %>").hide("<%= tblNexttDocScanner.ClientID %>");
                });

            }

            function rcbNexttGroup_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());
                    }
                }
            }


            function rcbNexttGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                //                args.get_context()["matchStr"] = sender.get_text();
            }

            function rcbNexttGroup_OnClientItemsRequested(sender, args) {

                if (sender.get_items().get_count() != 0) {
                    if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                        sender.commitChanges();
                    }
                    else if (sender.get_items().getItem(0).get_text() == "Session Expired") {
                        sender.get_items().clear();
                        sender.hideDropDown();
                        if (alertFlag == "YES") {
                            alertFlag = "NO";
                            alert("Session Expired");
                            return false;
                        }
                    }
                    else {
                        if (sender.get_items().getItem(0).get_text() == "Error") {
                            sender.get_items().clear();
                            sender.hideDropDown();
                            if (alertFlag == "YES") {
                                alertFlag = "NO";
                                alert("Problem in getting Groups. Please contact administrator");
                                return false;
                            }
                        }
                    }
                }
            }

            function RestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13) || (args.get_keyCode == 8) || (args.get_keyCode == 46)) {
                    args.set_cancel(true);
                }
            }

            function PreventBackSpaceTemp(sender, e) {
                if (sender.readOnly) {
                    var evt = e || window.event;
                    if (evt) {
                        var keyCode = evt.charCode || evt.keyCode;
                        if (keyCode === 8) {
                            if (evt.preventDefault) {
                                evt.preventDefault();
                            } else {
                                evt.returnValue = false;
                            }
                        }
                    }
                }
            }


        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblNexttDocScanner" runat="server" width="100%">
            <tr>
                <td>
                    <table>
                        <tr>
                            <td valign="top" style="white-space: nowrap;">
                                <asp:Label ID="lblGroupName" runat="server" Text="Group Name"> </asp:Label>
                            </td>
                            <td valign="top" style="white-space: nowrap; width: 300px">
                                <telerik:RadComboBox ID="rcbNexttGroup" runat="server" AutoPostBack="false" TabIndex="1"
                                    EmptyMessage="ALL" Filter="StartsWith" OnClientKeyPressing="rcbNexttGroup_OnClientKeyPressing"
                                    Width="280px" DropDownWidth="450px" EnableLoadOnDemand="true" OnClientItemsRequesting="rcbNexttGroup_OnClientItemsRequesting"
                                    MarkFirstMatch="true" DataTextField="name" OnClientItemsRequested="rcbNexttGroup_OnClientItemsRequested"
                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 250px;">
                                                    <asp:Label ID="lblGroupName" runat="server" Text="Group Name"></asp:Label>
                                                </td>
                                                <td align="left" style="width: 100px;">
                                                    <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate> 
                                                                                        <table>
                                                                                           <tr>
                                                                                                                                                                                      
                                                                                             
                                                                                                <td align="left" style="width: 250px;" >
                                                                                              #= Text #   
                                                                                             </td>
                                                                                              <td valign="top" align="left" style="width: 100px;" >
                                                                                                  #= Attributes.grp_num #  
                                                                                               </td>
                                                                                            </tr>
                                                                                        </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="NexttDocScanQueue.aspx" Method="GetNexttScanGroups">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top" style="white-space: nowrap;">
                                <asp:Label ID="lblStatus" runat="server" Text="Status"> </asp:Label>
                            </td>
                            <td valign="top" style="white-space: nowrap; width: 100px">
                                <telerik:RadComboBox ID="rcbStatus" runat="server" AutoPostBack="false" MarkFirstMatch="true"
                                    TabIndex="2" Width="90px" Filter="StartsWith" OnClientKeyPressing="rcbNexttGroup_OnClientKeyPressing"
                                    ChangeTextOnKeyBoardNavigation="true" HighlightTemplatedItems="true">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="New" Value="NEW" />
                                        <telerik:RadComboBoxItem Text="Pending" Value="PENDING" />
                                        <telerik:RadComboBoxItem Text="Completed" Value="COMPLETED" />
                                    </Items>
                                </telerik:RadComboBox>
                            </td>
                            <td valign="top" style="white-space: nowrap">
                                <asp:Label ID="lblReceivedDate" runat="server" Text="Received Date"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadDatePicker ID="rdpDate" runat="server" Width="120px">
                                    <DateInput ID="diFromDate" TabIndex="3" runat="server" DateFormat="MM-dd-yyyy" ClientEvents-OnKeyPress="RestrictEnterKey"
                                        onkeydown="PreventBackSpaceTemp(this, event);">
                                    </DateInput>
                                </telerik:RadDatePicker>
                            </td>
                            <td valign="top" style="white-space: nowrap">
                                <asp:Label ID="lblSearchStudent" runat="server" Text="Student"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbSerachStudent" runat="server" Width="180px">
                                </telerik:RadTextBox>
                            </td>
                            <td width="5px">
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbReceGetRecord" runat="server" Text="Get Record" TabIndex="4"
                                    ToolTip="Get Record">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                    <table>
                        <tr>
                            <td>
                                <telerik:RadGrid ID="rgNexttDocScanner" runat="server" AllowPaging="True" AllowSorting="True"
                                    ResolvedRenderMode="Classic" AutoGenerateColumns="False" Width="99%" GridLines="None"
                                    HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" PageSize="5">
                                    <ClientSettings Selecting-AllowRowSelect="true">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnGridCreated="rgNexttDocScanner_OnGridCreated" />
                                    </ClientSettings>
                                    <PagerStyle Mode="NumericPages" AlwaysVisible="true"></PagerStyle>
                                    <MasterTableView Width="100%" CommandItemDisplay="None" ClientDataKeyNames="stu_id, grp_id, nextt_doc_scan_id"
                                        DataKeyNames="stu_id, grp_id, nextt_doc_scan_id">
                                        <Columns>
                                            <telerik:GridTemplateColumn UniqueName="searchIcon">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="ibSearchCustomer" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                        Width="18px" Height="18px" />
                                                    <asp:ImageButton ID="imgbtnInsurance" runat="server" ToolTip="Insurance" ImageUrl="~/Picture/InsuranceIcon.png"
                                                        Width="20px" Height="20px" />
                                                </ItemTemplate>
                                                <HeaderStyle Width="60px"></HeaderStyle>
                                                <ItemStyle VerticalAlign="Top"></ItemStyle>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Student Name" UniqueName="student_name" SortExpression="student_name">
                                                <ItemTemplate>
                                                    <asp:Label runat="server" ID="lblStuName" Text='<%# Eval("student_name") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Width="130px"></HeaderStyle>
                                                <ItemStyle VerticalAlign="Top"></ItemStyle>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Found Student Info" UniqueName="found_student_info">
                                                <ItemTemplate>
                                                    <asp:Label runat="server" ID="lblFoundStuInfo" Text='<%# Eval("found_student_info") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Width="180px"></HeaderStyle>
                                                <ItemStyle VerticalAlign="Top"></ItemStyle>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Who Found" UniqueName="who_found" DataField="who_found"
                                                SortExpression="who_found">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblWhoFound" runat="server" Text='<%# Eval("who_found") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Width="100px"></HeaderStyle>
                                                <ItemStyle VerticalAlign="Top"></ItemStyle>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Student ID" UniqueName="student_id" DataField="student_id"
                                                SortExpression="student_id">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblStudentId" runat="server" Text='<%# Eval("student_id") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Width="80px"></HeaderStyle>
                                                <ItemStyle VerticalAlign="Top"></ItemStyle>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="School Name" UniqueName="school_name" DataField="school_name"
                                                SortExpression="school_name">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblSchoolName" runat="server" Text='<%# Eval("school_name") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Width="160px"></HeaderStyle>
                                                <ItemStyle VerticalAlign="Top"></ItemStyle>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn HeaderText="Received Date" UniqueName="received_date"
                                                SortExpression="received_date" DataField="received_date">
                                                <ItemTemplate>
                                                    <asp:Label ID="lblReceivedDate" runat="server" Text='<%# Eval("received_date","{0:MM-dd-yyyy}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle Width="85px"></HeaderStyle>
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center"></ItemStyle>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="front_image" UniqueName="front_image">
                                                <ItemTemplate>
                                                    <asp:LinkButton ID="lnkFrontImage" runat="server" ForeColor="Blue" Text="Front"></asp:LinkButton>
                                                </ItemTemplate>
                                                <HeaderStyle Width="45px"></HeaderStyle>
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center"></ItemStyle>
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="back_image" UniqueName="back_image">
                                                <ItemTemplate>
                                                    <asp:LinkButton ID="lnkBackImage" runat="server" ForeColor="Blue" Text="Back"></asp:LinkButton>
                                                </ItemTemplate>
                                                <HeaderStyle Width="45px"></HeaderStyle>
                                                <ItemStyle VerticalAlign="Top" HorizontalAlign="Center"></ItemStyle>
                                            </telerik:GridTemplateColumn>
                                            <%-- <telerik:GridTemplateColumn DataField="front_image" HeaderText="Front Image" UniqueName="front_image">
                                    <ItemTemplate>
                                        <telerik:RadBinaryImage runat="server" ID="rbiFrontImage" DataValue='<%# Eval("front_image") %>'
                                            AutoAdjustImageControlSize="false" Height="90px" Width="160px"></telerik:RadBinaryImage>
                                        <telerik:RadToolTip runat="server" ID="rttFront" TargetControlID="rbiFrontImage"
                                            HideEvent="ManualClose" Position="Center">
                                            <telerik:RadBinaryImage runat="server" ID="rbiFrontTool" DataValue='<%#Eval("front_image") %>' />
                                        </telerik:RadToolTip>
                                        <asp:HiddenField ID="hfFrontImageBase64" runat="server" Value='<%# Eval("front_image_base64") %>' />
                                    </ItemTemplate>
                                </telerik:GridTemplateColumn>--%>
                                            <%--<telerik:GridTemplateColumn DataField="back_image" HeaderText="Back Image" UniqueName="back_image">
                                    <ItemTemplate>
                                        <telerik:RadBinaryImage runat="server" ID="rbiBackImage" DataValue='<%# Eval("back_image") %>'
                                            AutoAdjustImageControlSize="false" Height="90px" Width="160px"></telerik:RadBinaryImage>
                                        <telerik:RadToolTip runat="server" ID="rttBack" TargetControlID="rbiBackImage" HideEvent="ManualClose"
                                            Position="Center">
                                            <telerik:RadBinaryImage runat="server" ID="rbiBackTool" DataValue='<%#Eval("back_image") %>' />
                                        </telerik:RadToolTip>
                                        <asp:HiddenField ID="hfBackImageBase64" runat="server" Value='<%# Eval("back_image_base64") %>' />
                                    </ItemTemplate>
                                </telerik:GridTemplateColumn>--%>
                                            <telerik:GridTemplateColumn UniqueName="PendingQueue">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgPending" runat="server" OnClick="imgPendingComplete_Click"
                                                        OnClientClick="return imgPendingComplete_OnClientClick()" Height="60px" Width="60px" />
                                                </ItemTemplate>
                                                <HeaderStyle Width="65px"></HeaderStyle>
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn UniqueName="CompleteQueue">
                                                <ItemTemplate>
                                                    <asp:ImageButton ID="imgComplete" runat="server" ImageUrl="~/Picture/CompleteImage.jpg"
                                                        OnClick="imgPendingComplete_Click" OnClientClick="return imgPendingComplete_OnClientClick()"
                                                        Height="60px" Width="60px" />
                                                </ItemTemplate>
                                                <HeaderStyle Width="65px"></HeaderStyle>
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Middle" />
                                            </telerik:GridTemplateColumn>
                                            <%--<telerik:GridButtonColumn Text="Delete" CommandName="Delete" ButtonType="FontIconButton">
                        <HeaderStyle Width="36px"></HeaderStyle>
                    </telerik:GridButtonColumn>--%>
                                        </Columns>
                                        <PagerStyle AlwaysVisible="True"></PagerStyle>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <%--<telerik:RadToolTipManager ID="rdtmFrontImage" runat="server" Text="test">
        </telerik:RadToolTipManager>--%>
                                <asp:HiddenField ID="hfSelStuID" runat="server" />
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <telerik:RadWindow ID="rwInsurance" runat="server" Modal="true" KeepInScreenBounds="true"
                                    Behaviors="Close, Move" VisibleStatusbar="false" OnClientShow="rwInsurance_OnClientShow"
                                    OnClientClose="rwInsurance_OnClientClose">
                                    <ContentTemplate>
                                        <div id="divInsurance" runat="server">
                                            <asp:Button ID="btnInsInfo" runat="server" Style="display: none;" />
                                            <UC:InsuranceInfoClient ID="ucInsuranceInfoClient" runat="server" />
                                            <%-- <UC:ucInsuranceInfo ID="ucInsuranceInfo" runat="server" />--%>
                                        </div>
                                    </ContentTemplate>
                                </telerik:RadWindow>
                                <UC:SelectStudent ID="ucSelectStudent" runat="server" />
                                <asp:Button ID="btnReset" runat="server" Style="display: none" />
                                <asp:HiddenField ID="hfSearchFromStudent" runat="server" Value="No" />
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    </form>
</body>
</html>
