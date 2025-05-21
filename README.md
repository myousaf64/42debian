# 42debian

<!-- Markdown Alert extensions for emphasizign critical information -->

<!-- [!NOTE]
> Highlights information that users should take into account, even when skimming.

> [!TIP]
> Optional information to help a user be more successful.

> [!IMPORTANT]
> Crucial information necessary for users to succeed.

> [!WARNING]
> Critical content demanding immediate user attention due to potential risks.

> [!CAUTION]
> Negative potential consequences of an action. -->

> [!NOTE]
> The basic steps are to:

> Create a chroot and install your packages there.
> Compress the chroot system into a file.
> Create and configure the disk image which will have the bootloader (isolinux), the kernel, the compressed file-system image and some other stuff.
> Burn the Cd and test it out.

> [!WARNING]
> bind your /dev to the chroot as well (not just devpts). Otherwise, grube-probe will error out and you won't be able to finish the installations. Replace /path/to/chroot/dev with your respective chroot.

to start the process
```bash
chmod +x prerequisites.sh && sudo ./prerequisites.sh
```
after the the script is done running and If you also bounded your /dev to the chroot, you should unbind that.
```bash
sudo umount /path/to/chroot/dev
```

Creating the Cd Image Directory and Populating it
```bash
sudo apt-get install syslinux squashfs-tools genisoimage
```

Resources:
- [ https://dev.to/vaiolabs_io/how-to-create-custom-debian-based-iso-4g37 ](Using xorriso, unsquashfs, and fakerooting to directly configure ISO)

https://help.ubuntu.com/community/LiveCDCustomizationFromScratch#Persistent_Data
https://askubuntu.com/questions/1259144/create-a-livecd-distrobution-iso-from-scratch
https://github.com/mvallim/live-custom-ubuntu-from-scratch
https://github.com/mvallim?tab=overview&from=2023-12-01&to=2023-12-31
https://github.com/kgilmer
https://itnext.io/how-to-create-a-custom-ubuntu-live-from-scratch-dd3b3f213f81
https://wiki.debian.org/DebianInstaller/Build
https://www.reddit.com/user/doc_willis/
https://www.linuxfromscratch.org/
https://www.reddit.com/r/linuxquestions/comments/11ww1rz/how_to_make_my_own_linux_distro/
https://www.google.com/search?q=make+a+custom+linux+distro&oq=make+a+custom+linux+distro&gs_lcrp=EgZjaHJvbWUyBggAEEUYOdIBCDYwNzZqMGo0qAIAsAIA&sourceid=chrome&ie=UTF-8
https://github.com/42paris/minilibx-linux
https://github.com/42paris/minilibx-linux/tree/7dc53a411a7d4ae286c60c6229bd1e395b0efb82
https://github.com/SeanAndrie/FdF/tree/ae9e4c77a8b577e33f779be4932ff634d6914b66
https://github.com/SeanAndrie/42-Cursus

