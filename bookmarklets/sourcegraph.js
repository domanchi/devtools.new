/**
 * Sourcegraph has better search functionality, and it is convenient to read on Github,
 * and search on (public) Sourcegraph. This bookmarklet aids the transition between the
 * two sites: from Github -> Sourcegraph.
 *
 * @param {string} pathname URL path of repository in Github
 * @returns sourcegraph URL
 */
function createLink(pathname) {
    // Extract owner/repo from the path (e.g., /owner/repo/...)
    const pathParts = pathname.split('/').filter(part => part);
    if (pathParts.length < 2) {
        alert('Not a valid GitHub repository page');
        return;
    }

    const owner = pathParts[0];
    const repo = pathParts[1];

    // Base Sourcegraph URL
    let sourcegraphUrl = `https://sourcegraph.com/github.com/${owner}/${repo}`;

    if (pathParts.length <= 2) {
        return sourcegraphUrl;
    }

    // Handle different GitHub URL patterns
    const action = pathParts[2]; // blob, tree, commit, etc.   
    if (action !== "blob" && action !== "tree") {
        const additionalPath = pathParts.slice(2).join('/');
        return sourcegraphUrl += `/-/${additionalPath}`;
    }

    const branch = pathParts[3];
    const filePath = pathParts.slice(4).join('/');
    
    // Check if it's main/master branch
    if (branch !== 'main' && branch !== 'master') {
        sourcegraphUrl += `@${branch}`;
    }

    if (filePath) {
        sourcegraphUrl += `/-/${action}/${filePath}`;
    }

    return sourcegraphUrl;
}

(function(hostname, pathname) {
    // Check if we're on GitHub
    if (hostname !== 'github.com') {
        alert('This bookmarklet only works on GitHub pages');
        return;
    }

    const url = createLink(pathname);
    if (!url) {
        return;
    }

    // Redirect to Sourcegraph
    window.location.href = url;
}(
    window.location.hostname,
    window.location.pathname,
))