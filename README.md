## tuxedo urls and content


### https://webfai.tuxedocomputers.com/ipxe/menu.ipxe 

```
#!ipxe

set type webfai
set ipxe_base_url https://static.tuxedocomputers.com/webfai/ipxe

chain ${ipxe_base_url}/menu.ipxe || goto failed
```


### https://static.tuxedocomputers.com/webfai/ipxe/menu.ipxe

```
#!ipxe

set ipxe_base_url https://static.tuxedocomputers.com/webfai/ipxe
set ipxe_directory prod


iseq ${type} leipzig && goto load_directory_menu ||
iseq ${type} webfai && goto load_directory_menu ||
set type intern

# only for legacy ipxe sticks
iseq ${prefix} https://webfai.tuxedocomputers.com/ipxe && goto load_directory_menu_prefix ||
iseq ${prefix} http://10.44.131.200/ipxe && goto load_directory_menu_prefix ||


:ipxe_directory_menu
menu iPXE Variant
item --gap --	---- iPXE Variant Directory ----
item prod       prod
item staging	staging
item dev        dev
item --gap --	---- System ----
item shell			iPXE Shell
item reboot			Reboot

choose --timeout 0 --default prod target && iseq ${target} dev && goto ipxe_dev_directory || set ipxe_directory ${target} && goto load_directory_menu
goto mfail


:ipxe_dev_directory
echo -n Enter iPXE-issue number: 
read ipxe_issue_number
set ipxe_directory dev/${ipxe_issue_number}
goto load_directory_menu

:load_directory_menu
iseq ${type} intern && chain ${ipxe_base_url}/${ipxe_directory}/developers.ipxe || 
chain ${ipxe_base_url}/${ipxe_directory}/menu.ipxe || 
goto failed

:load_directory_menu_prefix
iseq ${prefix} https://webfai.tuxedocomputers.com/ipxe && set type webfai || 
iseq ${prefix} http://10.44.131.200/ipxe && set type leipzig || 
goto load_directory_menu

:shell
echo Dropping to shell. Type `exit` to return to menu.
shell
goto menu

:reboot
reboot

:mfail
echo Boot failed! Dropping to shell. Type `exit` to return to menu.
goto shell
```


### https://static.tuxedocomputers.com/webfai/ipxe/prod/menu.ipxe

```
#!ipxe

set webfai_url https://static.tuxedocomputers.com/webfai
set leipzig_url 10.44.131.200
set augsburg_url 192.168.175.230

iseq ${type} developer_selection && goto load_and_start_kernel || 


set fai_variant_url ${webfai_url}/fai/prod
set fai_config_variant_url ${webfai_url}/fai_config/prod
set basefile_url_string 
set menu_language_string 
set apt_cacher_string 
set virtual_box_windows_string
set keep_dual_boot_string
set test_mirrors_string
set test_repos_string
set test_repos_selected no
set fai_end_type_string 
set os_string



set mode_string
iseq ${type} leipzig && goto set_leipzig_defaults || 
iseq ${type} webfai && goto load_and_start_kernel || 
set mode_string FAI_MODE=intern

###############################################
#	Step 1
#	FAI Variant
#
:fai_variant_menu
menu FAI Variant
item --gap --	---- FAI Variant Directory ----
item aux_cache	prod (cached in aux)
item prod		prod
item staging	staging
item dev		dev
item --gap --	---- System ----
item shell			iPXE Shell
item reboot			Reboot
choose --timeout 0 --default NONE target && set menu_selection_tmp ${target} && goto handle_fai_variant_menu
goto mfail

:handle_fai_variant_menu
iseq ${menu_selection_tmp} shell && goto shell ||
iseq ${menu_selection_tmp} reboot && goto reboot ||

iseq ${menu_selection_tmp} dev && goto fai_variant_dev_directory ||
set fai_variant_url ${webfai_url}/fai/${menu_selection_tmp}
iseq ${menu_selection_tmp} aux_cache && set fai_variant_url http://${augsburg_url}/fai ||
goto fai_config_variant_menu

:fai_variant_dev_directory
echo -n Enter FAI-issue number: 
read fai_variant_issue_number
set fai_variant_url ${webfai_url}/fai/dev/${fai_variant_issue_number}
goto fai_config_variant_menu



###############################################
#	Step 2
#	fai_config.tgz Variant
#
:fai_config_variant_menu
menu FAI Config Variant
item --gap --	---- fai_config.tgz Variant Directory ----
item aux_cache	prod (cached in aux)
item prod		prod
item staging	staging
item dev		dev
item --gap --	---- Navigation ----
item back			back
item --gap --	---- System ----
item shell			iPXE Shell
item reboot			Reboot
choose --timeout 0 --default NONE target && set menu_selection_tmp ${target} && goto handle_fai_config_variant_menu
goto mfail

:handle_fai_config_variant_menu
iseq ${menu_selection_tmp} shell && goto shell ||
iseq ${menu_selection_tmp} reboot && goto reboot ||

iseq ${menu_selection_tmp} back && goto fai_variant_menu ||
iseq ${menu_selection_tmp} dev && goto fai_config_variant_dev_directory ||
set fai_config_variant_url ${webfai_url}/fai_config/${menu_selection_tmp}
iseq ${menu_selection_tmp} aux_cache && set fai_config_variant_url http://${augsburg_url}/fai ||
goto apt_cacher_menu

:fai_config_variant_dev_directory
echo -n Enter FAI-Config-issue number: 
read fai_config_variant_issue_number
set fai_config_variant_url ${webfai_url}/fai_config/dev/${fai_config_variant_issue_number}
goto apt_cacher_menu



###############################################
#	Step 3
#	Language
#
:menu_language_menu
menu FAI Menu Language
item --gap --	---- FAI Menu Language ----
item EN		English
item DE		Deutsch
item NONE		None
item --gap --	---- Navigation ----
item back			back
item --gap --	---- System ----
item shell			iPXE Shell
item reboot			Reboot
choose --timeout 0 --default NONE target && set menu_selection_tmp ${target} && goto handle_menu_language_menu
goto mfail

:handle_menu_language_menu
iseq ${menu_selection_tmp} shell && goto shell ||
iseq ${menu_selection_tmp} reboot && goto reboot ||

iseq ${menu_selection_tmp} back && goto fai_config_variant_menu ||
iseq ${menu_selection_tmp} NONE && goto basefile_url_menu ||
set menu_language_string FAI_LANGUAGE="${menu_selection_tmp}"
goto basefile_url_menu


###############################################
#	Step 4
#	Basefile URL
#
:basefile_url_menu
menu Basefile URL
item --gap --	---- Basefile URL ----
item web		Web
item aux		Augsburg
item le		Leipzig
item NONE		None
item --gap --	---- Navigation ----
item back			back
item --gap --	---- System ----
item shell			iPXE Shell
item reboot			Reboot
choose --timeout 0 --default NONE target && set menu_selection_tmp ${target} && goto handle_basefile_url_menu
goto mfail

:handle_basefile_url_menu
iseq ${menu_selection_tmp} shell && goto shell ||
iseq ${menu_selection_tmp} reboot && goto reboot ||

iseq ${menu_selection_tmp} back && goto menu_language_menu ||

iseq ${menu_selection_tmp} NONE && goto apt_cacher_menu ||

iseq ${menu_selection_tmp} web && set basefile_url_string FAI_BASEFILEURL="https://webfai.tuxedocomputers.com/webfai-basefiles/" ||
iseq ${menu_selection_tmp} aux && set basefile_url_string FAI_BASEFILEURL="ftp://${augsburg_url}/basefiles/" ||
iseq ${menu_selection_tmp} le && set basefile_url_string FAI_BASEFILEURL="http://${leipzig_url}/basefiles/" ||
goto apt_cacher_menu



###############################################
#	Step 5
#	APT-Cacher
#
:apt_cacher_menu
menu APT Cacher
item --gap --	---- APT Cacher ----
item aux		Augsburg
item le		Leipzig
item NONE		None
item --gap --	---- Navigation ----
item back			back
item --gap --	---- System ----
item shell			iPXE Shell
item reboot			Reboot
choose --timeout 0 --default NONE target && set menu_selection_tmp ${target} && goto handle_apt_cacher_menu
goto mfail

:handle_apt_cacher_menu
iseq ${menu_selection_tmp} shell && goto shell ||
iseq ${menu_selection_tmp} reboot && goto reboot ||

iseq ${menu_selection_tmp} back && goto fai_config_variant_menu ||

iseq ${menu_selection_tmp} NONE && set apt_cacher_string APT_PROXY="" ||
iseq ${menu_selection_tmp} aux && set apt_cacher_string APT_PROXY="${augsburg_url}:3142" ||
iseq ${menu_selection_tmp} le && set apt_cacher_string APT_PROXY="${leipzig_url}:3142" ||
goto load_and_start_kernel



###############################################
#	Step 6
#	Virtual Box Windows
#
:virtual_box_windows_menu
menu Virtual Box Windows
item --gap --	---- Virtual Box Windows ----
item WIN11		Windows 11
item NONE		None
item --gap --	---- Navigation ----
item back			back
item --gap --	---- System ----
item shell			iPXE Shell
item reboot			Reboot
choose --timeout 0 --default NONE target && set menu_selection_tmp ${target} && goto handle_virtual_box_windows_menu
goto mfail

:handle_virtual_box_windows_menu
iseq ${menu_selection_tmp} shell && goto shell ||
iseq ${menu_selection_tmp} reboot && goto reboot ||

iseq ${menu_selection_tmp} back && goto basefile_url_menu ||

set virtual_box_windows_string FAI_VB_SELECTION=${menu_selection_tmp}
goto keep_dual_boot_menu



###############################################
#	Step 7
#	Keep Dual Boot
#
:keep_dual_boot_menu
menu Keep Dual Boot
item --gap --	---- Keep Dual Boot ----
item YES		yes
item NO			no
item NONE		None
item --gap --	---- Navigation ----
item back			back
item --gap --	---- System ----
item shell			iPXE Shell
item reboot			Reboot
choose --timeout 0 --default NONE target && set menu_selection_tmp ${target} && goto handle_keep_dual_boot_menu
goto mfail

:handle_keep_dual_boot_menu
iseq ${menu_selection_tmp} shell && goto shell ||
iseq ${menu_selection_tmp} reboot && goto reboot ||

iseq ${menu_selection_tmp} back && goto virtual_box_windows_menu ||

set virtual_box_windows_string FAI_DUAL_BOOT_SELECTION=${menu_selection_tmp}
goto logserver_url_menu



###############################################
#	Step 8
#	Logserver
#
:logserver_url_menu
menu Logserver
item --gap --	---- Logserver ----
item aux		Augsburg
item le			Leipzig
item NONE		None
item --gap --	---- Navigation ----
item back			back
item --gap --	---- System ----
item shell			iPXE Shell
item reboot			Reboot
choose --timeout 0 --default NONE target && set menu_selection_tmp ${target} && goto handle_logserver_url_menu
goto mfail

:handle_logserver_url_menu
iseq ${menu_selection_tmp} shell && goto shell ||
iseq ${menu_selection_tmp} reboot && goto reboot ||

iseq ${menu_selection_tmp} back && goto basefile_url_menu ||

iseq ${menu_selection_tmp} NONE && goto keep_dual_boot_menu ||

iseq ${menu_selection_tmp} aux && set logserver_url_string LOGSERVER=${augsburg_url} ||
iseq ${menu_selection_tmp} le && set logserver_url_string LOGSERVER=${leipzig_url} ||
goto test_mirrors_menu



###############################################
#	Step 9
#	Test Mirrors
#
:test_mirrors_menu
menu Test Mirrors
item --gap --	---- Test Mirrors ----
item TUXEDO			Tuxedo-Mirrors
item TUXEDO_TEST	Tuxedo-Test-Mirrors
item UBUNTU			Ubuntu-Mirrors
item NONE			None
item --gap --	---- Navigation ----
item back			back
item --gap --	---- System ----
item shell			iPXE Shell
item reboot			Reboot
choose --timeout 0 --default NONE target && set menu_selection_tmp ${target} && goto handle_test_mirrors_menu
goto mfail

:handle_test_mirrors_menu
iseq ${menu_selection_tmp} shell && goto shell ||
iseq ${menu_selection_tmp} reboot && goto reboot ||

iseq ${menu_selection_tmp} back && goto logserver_url_menu ||

iseq ${menu_selection_tmp} NONE && goto test_repos_menu ||

set test_mirrors_string FAI_MIRRORS=${menu_selection_tmp}
goto test_repos_menu



###############################################
#	Step 10
#	Test Deb Repos
#
:test_repos_menu
echo Already selected: ${test_repos_string}
menu Test Deb Repos
item --gap --	---- Test Deb Repos ----
item testdeb			testdeb
item testdeb2		testdeb2
item tomtedeb		tomtedeb
item madeb			madeb
item staging-jammy-wse			staging jammy-wse
item staging		staging
item --gap --	---- Navigation ----
item back			back
item NONE			continue
item --gap --	---- System ----
item shell			iPXE Shell
item reboot			Reboot
choose --timeout 0 --default NONE target && set menu_selection_tmp ${target} && goto handle_test_repos_menu
goto mfail

:handle_test_repos_menu
iseq ${menu_selection_tmp} shell && goto shell ||
iseq ${menu_selection_tmp} reboot && goto reboot ||

iseq ${menu_selection_tmp} back && goto test_mirrors_menu ||

iseq ${menu_selection_tmp} NONE && goto test_repos_selection_finished ||

set test_repos_selected yes
iseq ${menu_selection_tmp} testdeb && set test_repos_string ${test_repos_string}|deb http://testdeb.tuxedocomputers.com/ubuntu jammy main ||
iseq ${menu_selection_tmp} testdeb2 && set test_repos_string ${test_repos_string}|deb http://testdeb2.tuxedocomputers.com/ubuntu jammy main ||
iseq ${menu_selection_tmp} tomtedeb && set test_repos_string ${test_repos_string}|deb http://tomtedeb.tuxedocomputers.com/ubuntu jammy main ||
iseq ${menu_selection_tmp} madeb && set test_repos_string ${test_repos_string}|deb http://madeb.tuxedocomputers.com/ubuntu jammy main ||
iseq ${menu_selection_tmp} staging-jammy-wse && set test_repos_string ${test_repos_string}|deb http://staging.tuxedocomputers.com/ubuntu jammy-wse main ||
iseq ${menu_selection_tmp} staging && set test_repos_string ${test_repos_string}|deb http://staging.tuxedocomputers.com/ubuntu jammy main ||

# no error, we want to enable multiple repos
goto test_repos_menu


:test_repos_selection_finished
iseq ${test_repos_selected} no && goto fai_end_type_menu ||
set test_repos_string TEST_REPOS="${test_repos_string}"
goto fai_end_type_menu



###############################################
#	Step 11
#	FAI End Type
#
:fai_end_type_menu
menu FAI End Type
item --gap --	---- How to end? ----
item NONE			Wait
item auto-reboot			Auto-Reboot
item auto-shutdown		Auto-Shutdown
item --gap --	---- Navigation ----
item back			back
item --gap --	---- System ----
item shell			iPXE Shell
item reboot			Reboot
choose --timeout 0 --default NONE target && set menu_selection_tmp ${target} && goto handle_fai_end_type_menu
goto mfail

:handle_fai_end_type_menu
iseq ${menu_selection_tmp} shell && goto shell ||
iseq ${menu_selection_tmp} reboot && goto reboot ||

iseq ${menu_selection_tmp} back && goto test_repos_menu ||

iseq ${menu_selection_tmp} NONE && goto os_menu ||

set fai_end_type_string FAI_END_TYPE="${menu_selection_tmp}"
goto os_menu


###############################################
#	Step 12
#	OS Selection
#
:os_menu
menu OS Selection
item --gap --	---- OS Selection ----
item NONE								No Selection
item --gap --	---- TUXEDO OS ----
item TUXEDO_OS								TUXEDO_OS
item TUXEDO_OS_(Crypt)						TUXEDO_OS_(Crypt)
item --gap --	---- Ubuntus ----
item Ubuntu_22.04							Ubuntu_22.04
item Ubuntu_22.04_(Crypt)					Ubuntu_22.04_(Crypt)
item elementary_OS_7.1						elementary_OS_7.1
item elementary_OS_7.1_(Crypt)				elementary_OS_7.1_(Crypt)
item Ubuntu_24.04							Ubuntu_24.04
item Ubuntu_24.04_(Crypt)					Ubuntu_24.04_(Crypt)
item Kubuntu_24.04							Kubuntu_24.04
item Kubuntu_24.04_(Crypt)					Kubuntu_24.04_(Crypt)
item Ubuntu_MATE_24.04						Ubuntu_MATE_24.04
item Ubuntu_MATE_24.04_(Crypt)				Ubuntu_MATE_24.04_(Crypt)
item Xubuntu_24.04							Xubuntu_24.04
item Xubuntu_24.04_(Crypt)					Xubuntu_24.04_(Crypt)
item --gap --	---- Manjaros ----
item Manjaro_KDE_Plasma						Manjaro_KDE_Plasma
item Manjaro_XFCE							Manjaro_XFCE
item Manjaro_Gnome							Manjaro_Gnome
#item --gap --	---- openSUSEs ----
#item openSUSE_Leap_15.5_KDE					openSUSE_Leap_15.5_KDE
#item openSUSE_Leap_15.5_KDE_(Crypt)			openSUSE_Leap_15.5_KDE_(Crypt)
#item openSUSE_Leap_15.5_Gnome				openSUSE_Leap_15.5_Gnome
#item openSUSE_Leap_15.5_Gnome_(Crypt)		openSUSE_Leap_15.5_Gnome_(Crypt)
#item openSUSE_Leap_15.5_XFCE				openSUSE_Leap_15.5_XFCE
#item openSUSE_Leap_15.5_XFCE_(Crypt)		openSUSE_Leap_15.5_XFCE_(Crypt)
item --gap --	---- Navigation ----
item back			back
item --gap --	---- System ----
item shell			iPXE Shell
item reboot			Reboot
choose --timeout 0 --default NONE target && set menu_selection_tmp ${target} && goto handle_os_menu
goto mfail

:handle_os_menu
iseq ${menu_selection_tmp} shell && goto shell ||
iseq ${menu_selection_tmp} reboot && goto reboot ||

iseq ${menu_selection_tmp} back && goto fai_end_type_menu ||

iseq ${menu_selection_tmp} NONE && goto load_and_start_kernel ||

set os_string FAI_DISTRIBUTION="${menu_selection_tmp}" ||
goto load_and_start_kernel



:load_and_start_kernel
initrd ${fai_variant_url}/initrd.img || goto mfail

set tuxedo_gemini_string TUXEDO Gemini Gen3 AMD
iseq ${product} ${tuxedo_gemini_string} && set i8042_parameters  || set i8042_parameters i8042.reset i8042.nomux i8042.nopnp i8042.noloop

kernel ${fai_variant_url}/vmlinuz initrd=initrd.img \
	hostname=fai \
	root=live:${fai_variant_url}/squashfs.img \
	FAI_CONFIG_SRC=${fai_config_variant_url}/fai_config.tgz \
	FAI_FLAGS="menu,verbose,createvt" \
	FAI_ACTION="install" \
	${menu_language_string} \
	${apt_cacher_string} \
	${basefile_url_string} \
	${virtual_box_windows_string} \
	${keep_dual_boot_string} \
	${test_mirrors_string} \
	${test_repos_string} \
	${fai_end_type_string} \
	${os_string} \
	${mode_string} \
	IPXE_USB_STICK_VERSION="${ipxe_version}" \
	boot=live ro \
	rd.live.image rd.neednet ip=dhcp nomodeset \
	${i8042_parameters}
boot || goto mfail



:set_leipzig_defaults
set mode_string FAI_MODE=leipzig || 
set basefile_url_string FAI_BASEFILEURL="http://${leipzig_url}/basefiles/"
set menu_language_string FAI_LANGUAGE=DE
set apt_cacher_string APT_PROXY="${leipzig_url}:3142"
set test_mirrors_string FAI_MIRRORS=TUXEDO

set fai_variant_url http://${leipzig_url}/fai
set fai_config_variant_url http://${leipzig_url}/fai

goto load_and_start_kernel



:shell
set menu-timeout 0
echo Dropping to shell. Type `exit` to return to menu.
shell
goto menu

:reboot
reboot

:mfail
echo Boot failed! Dropping to shell. Type `exit` to return to menu.
goto shell

```

