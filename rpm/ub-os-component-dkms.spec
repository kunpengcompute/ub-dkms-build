%global debug_package %{nil}
%{!?kernelver: %define kernelver %(uname -r)}
%{!?with_devel: %define with_devel 0}
%{!?vendor_cflags: %define vendor_cflags ""}

Name:           ub-os-component-dkms
Version:        PACKAGE_VERSION_NEED_TO_REPLACE
Release:        1
Summary:        UB OS Component (DKMS)
License:        GPL
Requires:       dkms
Requires:       kernel-devel
Requires:       make

Source0:        ub-os-component-dkms-%{version}.tar.gz

%description
The Out-Of-Tree kernel modules of UB OS Component

%if %{with_devel}
%package kmod
Summary:        UB OS component binary package
BuildRequires:  kernel-devel,gcc,make

%description kmod
UB OS component binary kernel modules

%package devel
Summary:        UB OS component development package
BuildRequires:  kernel-devel,gcc,make

%description devel
UB OS component development files, including header files and Module.symvers
for secondary development.
%endif

%prep
%setup -q -n ub-os-component-dkms-%{version}

%build
%if %{with_devel}
make -j`nproc` kernelver=%{kernelver} VENDOR_CFLAGS="%{vendor_cflags}"
%endif

%install
rm -rf %{buildroot}

%if %{with_devel}
#install ub-os-component-dkms-bin
mkdir -p %{buildroot}/lib/modules/%{kernelver}/updates/
find %{_builddir}/%{name}-%{version} -name "*.ko" | xargs -I {} cp -a {} %{buildroot}/lib/modules/%{kernelver}/updates/

#install ub-os-component-dkms-devel
mkdir -p %{buildroot}/usr/src/%{name}-dev
cp -a include %{buildroot}/usr/src/%{name}-dev
mkdir -p %{buildroot}/usr/include
mv %{buildroot}/usr/src/%{name}-dev/include/uapi/* %{buildroot}/usr/include/
rm -rf %{buildroot}/usr/src/%{name}-dev/include/uapi
cp -a Module.symvers %{buildroot}/usr/src/%{name}-dev/

make clean kernelver=%{kernelver}
%endif

# install ub-os-component-dkms
mkdir -p %{buildroot}/usr/src/%{name}-%{version}
cp -a . %{buildroot}/usr/src/%{name}-%{version}/

%post
dkms add -m %{name} -v %{version} || true
dkms build -m %{name} -v %{version} || true
dkms install -m %{name} -v %{version} || true

%preun
dkms remove -m %{name} -v %{version} --all || true

%files
/usr/src/%{name}-%{version}/

%if %{with_devel}
%files kmod
/lib/modules/%{kernelver}/updates/

%post kmod
depmod -a

%postun kmod
depmod -a

%files devel
/usr/src/%{name}-dev/
/usr/include/
%endif

%changelog
* Thu Jul 16 2026 will_niutao <niutao2@huawei.com> - 1.0-1
- init
