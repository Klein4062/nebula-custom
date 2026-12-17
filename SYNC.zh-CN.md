# Nebula 上游同步

[上游项目](https://github.com/NebulaModTeam/nebula) 的默认分支是 `master`。本 Fork 的 [master](https://github.com/Klein4062/nebula-custom/tree/master) 只接收上游提交，日常开发放在 [custom](https://github.com/Klein4062/nebula-custom/tree/custom)。上游主分支可能包含尚未发布的代码。

## 同步上游

在仓库根目录打开 PowerShell，先提交或暂存手头的修改，确保 `git status` 显示工作区干净。

```powershell
git switch custom
.\tools\Sync-Upstream.ps1
git log --oneline custom..master
```

脚本从 `upstream` 拉取最新的 `master`，快进本地和 GitHub Fork 的 `master`，并显示尚未合入 `custom` 的提交数。它只在手动运行时同步。若任一 `master` 有独立提交，脚本会停止，保留分支历史。

## 合入定制分支

决定跟进上游时，运行以下命令。它会先执行同步，再合并到本地 `custom` 并更新子模块。

```powershell
.\tools\Sync-Upstream.ps1 -Merge
git diff --stat origin/custom..HEAD
```

遇到冲突时，可用 `git merge --abort` 取消本次合并。若选择解决冲突，完成 `git add` 和 `git merge --continue` 后再执行 `git submodule update --init --recursive`。检查改动并完成测试后，用 `git push origin custom` 发布。脚本不会自动推送 `custom`。

## 在新电脑上检出

需要 Git 及具备 Fork 写权限的 GitHub 账号才能推送。以下配置只需在新克隆中做一次。

```powershell
git clone --recurse-submodules --branch custom https://github.com/Klein4062/nebula-custom.git
Set-Location nebula-custom
git remote add upstream https://github.com/NebulaModTeam/nebula.git
git remote set-url --push upstream DISABLED
git config --local remote.pushDefault origin
```

保留上游的 [GPL-3.0 许可证](LICENSE)。公开仓库中请勿提交个人存档、连接密码、玩家密钥或本地游戏文件。
