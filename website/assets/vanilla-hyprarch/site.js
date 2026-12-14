'use strict';

const copyButton = document.querySelector('[data-copy]');
const commands = document.querySelector('#install-commands');
const copyStatus = document.querySelector('#copy-status');

if (copyButton && commands && copyStatus && navigator.clipboard) {
  copyButton.hidden = false;
  copyButton.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(commands.textContent.trim() + '\n');
      copyStatus.textContent = 'Commands copied. Run them in Bash as your regular user.';
      copyButton.textContent = 'Copied ✓';
      window.setTimeout(() => { copyButton.textContent = 'Copy commands ⧉'; }, 3500);
    } catch {
      copyStatus.textContent = 'Select and copy the commands directly from the panel.';
    }
  });
}
